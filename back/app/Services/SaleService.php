<?php

namespace App\Services;

use App\Models\Drug;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\Shift;
use App\Models\StockBatch;
use App\Models\StockMovement;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SaleService
{
    public function __construct(
        protected AvailabilityService $availability,
        protected FefoService $fefo,
        protected CashboxService $cashbox,
    ) {}

    /**
     * Server-authoritative sale: FEFO deduction, prices from catalog,
     * discount/payment/shift validated here. No credit sales in MVP.
     *
     * @param  array  $payment  ['method' => cash|card|mixed, 'cash_amount' => ?, 'card_amount' => ?]
     */
    public function createSale(
        int $pharmacyId,
        array $items,
        float $discount = 0,
        array $payment = [],
        ?int $userId = null,
        ?int $shiftId = null,
        ?string $clientRequestId = null,
        ?string $userRole = null,
        float $taxAmount = 0,
    ): Sale {
        return DB::transaction(function () use ($pharmacyId, $items, $discount, $payment, $userId, $shiftId, $clientRequestId, $taxAmount) {
            // Idempotent replay: a retried submission with the same client
            // key returns the original invoice without touching stock again.
            if ($clientRequestId) {
                $existing = Sale::withoutGlobalScopes()
                    ->where('pharmacy_id', $pharmacyId)
                    ->where('client_request_id', $clientRequestId)
                    ->first();
                if ($existing) {
                    return $existing->load('items');
                }
            }
            if ($shiftId) {
                $shift = Shift::withoutGlobalScopes()->findOrFail($shiftId);
                if ($shift->status !== 'open' || (int) $shift->pharmacy_id !== (int) $pharmacyId) {
                    throw ValidationException::withMessages(['shift_id' => 'الوردية غير مفتوحة أو لا تخص هذه الصيدلية.']);
                }
                if ($userId && (int) $shift->user_id !== (int) $userId && $userRole === 'cashier') {
                    throw ValidationException::withMessages(['shift_id' => 'الوردية تخص كاشير آخر.']);
                }
            }

            $sale = Sale::create([
                'pharmacy_id' => $pharmacyId,
                'user_id' => $userId,
                'shift_id' => $shiftId,
                'client_request_id' => $clientRequestId,
                'total' => 0,
                'discount' => $discount,
            ]);

            $subtotal = 0;
            $cogs = 0;
            $drugIds = [];
            $drugs = Drug::whereIn('id', array_column($items, 'drug_id'))->get()->keyBy('id');

            foreach ($items as $item) {
                $drugId = $item['drug_id'];
                $qty = (int) $item['qty'];

                if ($qty <= 0) {
                    throw ValidationException::withMessages(['items.*.qty' => 'Quantity must be positive.']);
                }

                $batches = $this->fefo->pickBatches($pharmacyId, $drugId, $qty);
                $drug = $drugs[$drugId] ?? null;
                if (! $drug) {
                    throw ValidationException::withMessages(['items.*.drug_id' => 'Drug not found.']);
                }
                $unitPrice = (float) $drug->price;

                foreach ($batches as $batchTake) {
                    $batch = $batchTake->batch;
                    $take = $batchTake->take;
                    $before = (int) $batch->qty;

                    $batch->qty -= $take;
                    $batch->save();

                    SaleItem::create([
                        'sale_id' => $sale->id,
                        'drug_id' => $drugId,
                        'stock_batch_id' => $batch->id,
                        'qty' => $take,
                        'unit_price' => $unitPrice,
                        'unit_cost' => (float) ($batch->unit_cost ?? 0),
                    ]);

                    StockMovement::create([
                        'pharmacy_id' => $pharmacyId,
                        'user_id' => $userId,
                        'drug_id' => $drugId,
                        'stock_batch_id' => $batch->id,
                        'type' => 'sale',
                        'qty_change' => -$take,
                        'qty_before' => $before,
                        'qty_after' => $before - $take,
                        'ref' => 'sale '.$sale->id,
                    ]);

                    $cogs += (float) ($batch->unit_cost ?? 0) * $take;
                }

                $subtotal += $unitPrice * $qty;
                $drugIds[] = $drugId;
            }

            if ($discount < 0) {
                throw ValidationException::withMessages(['discount' => 'Discount cannot be negative.']);
            }
            if ($discount > $subtotal) {
                throw ValidationException::withMessages(['discount' => 'Discount cannot exceed subtotal.']);
            }
            if ($taxAmount < 0) {
                throw ValidationException::withMessages(['tax_amount' => 'Tax cannot be negative.']);
            }

            $total = max(0, round($subtotal - $discount + $taxAmount, 2));

            // Resolve payment split server-side.
            $method = $payment['method'] ?? 'cash';
            $cashAmount = isset($payment['cash_amount']) ? (float) $payment['cash_amount'] : null;
            $cardAmount = isset($payment['card_amount']) ? (float) $payment['card_amount'] : null;
            if ($method === 'cash') {
                $cashAmount = $total;
                $cardAmount = 0.0;
            } elseif ($method === 'card') {
                $cardAmount = $total;
                $cashAmount = 0.0;
            } elseif ($method === 'mixed') {
                $cashAmount ??= 0.0;
                $cardAmount ??= 0.0;
                if (bccomp(bcadd((string) $cashAmount, (string) $cardAmount, 2), bcadd((string) $total, '0', 2), 2) !== 0) {
                    throw ValidationException::withMessages(['payment' => 'مجموع النقدي والبطاقة يجب أن يساوي إجمالي الفاتورة.']);
                }
                if ($cashAmount <= 0 || $cardAmount <= 0) {
                    throw ValidationException::withMessages(['payment' => 'الدفع المختلط يتطلب مبلغاً نقدياً وبطاقة معاً.']);
                }
            } else {
                throw ValidationException::withMessages(['payment_method' => 'طريقة دفع غير مدعومة. لا يوجد بيع آجل.']);
            }

            $sale->update([
                'subtotal' => $subtotal,
                'total' => $total,
                'discount' => $discount,
                'tax_amount' => $taxAmount,
                'cogs' => round($cogs, 2),
                'payment_method' => $method,
                'cash_amount' => $cashAmount,
                'card_amount' => $cardAmount,
                'status' => 'completed',
            ]);

            if ($cashAmount > 0) {
                $this->cashbox->record((int) $pharmacyId, $shiftId, $userId, 'sale', 'in', (float) $cashAmount, 'cash', Sale::class, $sale->id, 'sale '.$sale->id);
            }
            if ($cardAmount > 0) {
                $this->cashbox->record((int) $pharmacyId, $shiftId, $userId, 'sale', 'in', (float) $cardAmount, 'card', Sale::class, $sale->id, 'sale '.$sale->id);
            }

            $this->availability->updateAvailabilityForDrugs($pharmacyId, array_unique($drugIds));

            return $sale->load('items');
        });
    }

    /** Legacy full-return used by existing tests; new flow is ReturnService. */
    public function returnSale(int $pharmacyId, int $saleId): void
    {
        $sale = Sale::where('pharmacy_id', $pharmacyId)->findOrFail($saleId);

        DB::transaction(function () use ($sale, $pharmacyId) {
            $drugIds = [];

            foreach ($sale->items as $item) {
                $batch = StockBatch::find($item->stock_batch_id);
                $before = $batch ? (int) $batch->qty : null;
                if ($batch) {
                    $batch->qty += $item->qty;
                    $batch->save();
                }

                StockMovement::create([
                    'pharmacy_id' => $sale->pharmacy_id,
                    'drug_id' => $item->drug_id,
                    'stock_batch_id' => $item->stock_batch_id,
                    'type' => 'return',
                    'qty_change' => $item->qty,
                    'qty_before' => $before,
                    'qty_after' => $before !== null ? $before + $item->qty : null,
                    'ref' => 'return sale '.$sale->id,
                ]);

                $drugIds[] = $item->drug_id;
            }

            $sale->update(['status' => 'returned']);
            $this->availability->updateAvailabilityForDrugs($pharmacyId, array_unique($drugIds));
        });
    }

    public function calculateTotals(array $items): array
    {
        $drugIds = array_column($items, 'drug_id');
        $drugs = Drug::whereIn('id', $drugIds)->get()->keyBy('id');

        $subtotal = 0;
        foreach ($items as $item) {
            $drug = $drugs[$item['drug_id']] ?? null;
            $unitPrice = $drug?->price ?? 0;
            $subtotal += $unitPrice * $item['qty'];
        }

        return [
            'subtotal' => $subtotal,
            'items' => $items,
        ];
    }
}
