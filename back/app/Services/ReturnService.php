<?php

namespace App\Services;

use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use App\Models\PurchaseReturn;
use App\Models\PurchaseReturnItem;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\SaleReturn;
use App\Models\SaleReturnItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class ReturnService
{
    public function __construct(
        protected AvailabilityService $availability,
        protected CashboxService $cashbox,
    ) {}

    /**
     * Customer return linked to the original sale. Only `sellable` items
     * go back to sellable stock; inspect/damaged are held (ledger row with
     * zero qty change) until a pharmacist verifies them. Refund is computed
     * server-side from the original unit prices.
     *
     * $items: [{sale_item_id, qty, condition}]
     */
    public function createCustomerReturn(int $branchId, int $saleId, array $items, ?string $reason = null, string $refundMethod = 'cash', ?int $userId = null, ?int $shiftId = null): SaleReturn
    {
        return DB::transaction(function () use ($branchId, $saleId, $items, $reason, $refundMethod, $userId, $shiftId) {
            $sale = Sale::withoutGlobalScopes()->whereKey($saleId)->lockForUpdate()->firstOrFail();
            if ((int) $sale->branch_id !== $branchId && $sale->branch_id !== null) {
                throw ValidationException::withMessages(['sale_id' => 'الفاتورة لا تخص هذه الصيدلية.']);
            }

            $return = SaleReturn::create([
                'pharmacy_id' => $sale->pharmacy_id,
                'branch_id' => $branchId,
                'sale_id' => $sale->id,
                'shift_id' => $shiftId,
                'user_id' => $userId,
                'reason' => $reason,
                'refund_method' => $refundMethod,
                'refund_amount' => 0,
                'cogs_reversed' => 0,
            ]);

            $refund = 0.0;
            $cogsReversed = 0.0;
            $drugIds = [];

            foreach ($items as $item) {
                $saleItem = SaleItem::withoutGlobalScopes()->whereKey($item['sale_item_id'])
                    ->where('sale_id', $sale->id)->lockForUpdate()->first();
                if (! $saleItem) {
                    throw ValidationException::withMessages(['items' => 'بند فاتورة غير موجود.']);
                }

                $qty = (int) $item['qty'];
                $condition = $item['condition'] ?? 'sellable';
                if (! in_array($condition, ['sellable', 'inspect', 'damaged'], true)) {
                    throw ValidationException::withMessages(['items.*.condition' => 'حالة منتج غير صحيحة.']);
                }
                $returnable = (int) $saleItem->qty - (int) ($saleItem->returned_qty ?? 0);
                if ($qty <= 0 || $qty > $returnable) {
                    throw ValidationException::withMessages(['items' => 'الكمية المرتجعة تتجاوز المباع.']);
                }

                $batch = $saleItem->stock_batch_id ? StockBatch::withoutGlobalScopes()->find($saleItem->stock_batch_id) : null;
                $before = $batch ? (int) $batch->qty : null;
                $appliedQty = 0;

                if ($batch && $condition === 'sellable') {
                    $batch->qty += $qty;
                    $batch->save();
                    $appliedQty = $qty;
                    $cogsReversed += (float) ($saleItem->unit_cost ?? $batch->unit_cost ?? 0) * $qty;
                }

                StockMovement::create([
                    'pharmacy_id' => $sale->pharmacy_id,
                    'branch_id' => $branchId,
                    'user_id' => $userId,
                    'drug_id' => $saleItem->drug_id,
                    'stock_batch_id' => $saleItem->stock_batch_id,
                    'type' => $condition === 'sellable' ? 'return' : 'return_'.$condition,
                    'qty_change' => $appliedQty,
                    'qty_before' => $before,
                    'qty_after' => $batch ? (int) $batch->qty : null,
                    'reason' => $reason,
                    'ref' => 'sale_return '.$return->id,
                ]);

                SaleReturnItem::create([
                    'sale_return_id' => $return->id,
                    'sale_item_id' => $saleItem->id,
                    'drug_id' => $saleItem->drug_id,
                    'stock_batch_id' => $saleItem->stock_batch_id,
                    'qty' => $qty,
                    'condition' => $condition,
                    'unit_price' => (float) $saleItem->unit_price,
                    'unit_cost' => (float) ($saleItem->unit_cost ?? 0),
                ]);

                $saleItem->increment('returned_qty', $qty);
                $refund += (float) $saleItem->unit_price * $qty;
                $drugIds[] = $saleItem->drug_id;
            }

            $return->update(['refund_amount' => round($refund, 2), 'cogs_reversed' => round($cogsReversed, 2)]);

            // Refresh sale status from returned quantities.
            $sale->load('items');
            $fully = $sale->items->every(fn ($i) => (int) ($i->returned_qty ?? 0) >= (int) $i->qty);
            $any = $sale->items->contains(fn ($i) => (int) ($i->returned_qty ?? 0) > 0);
            $sale->update(['status' => $fully ? 'returned' : ($any ? 'partially_returned' : 'completed')]);

            if ($refund > 0) {
                $this->cashbox->record((int) $sale->pharmacy_id, $branchId, $shiftId, $userId, 'sale_return', 'out', round($refund, 2), $refundMethod === 'card' ? 'card' : 'cash', SaleReturn::class, $return->id, 'return sale '.$sale->id);
            }

            $this->availability->updateAvailabilityForDrugs($branchId, array_unique($drugIds));

            return $return->load('items');
        });
    }

    /**
     * Supplier return against an original purchase invoice/batch.
     * $items: [{drug_id, stock_batch_id, qty, purchase_item_id?}]
     */
    public function createSupplierReturn(int $branchId, int $purchaseInvoiceId, array $items, ?string $reason = null, ?int $userId = null): PurchaseReturn
    {
        return DB::transaction(function () use ($branchId, $purchaseInvoiceId, $items, $reason, $userId) {
            $invoice = PurchaseInvoice::withoutGlobalScopes()->whereKey($purchaseInvoiceId)->firstOrFail();

            $return = PurchaseReturn::create([
                'pharmacy_id' => $invoice->pharmacy_id,
                'branch_id' => $branchId,
                'purchase_invoice_id' => $invoice->id,
                'supplier_id' => $invoice->supplier_id,
                'user_id' => $userId,
                'reason' => $reason,
                'amount' => 0,
            ]);

            $amount = 0.0;
            $drugIds = [];

            foreach ($items as $item) {
                $qty = (int) $item['qty'];
                $batch = isset($item['stock_batch_id']) ? StockBatch::withoutGlobalScopes()->whereKey($item['stock_batch_id'])->lockForUpdate()->first() : null;
                if (! $batch || (int) $batch->qty < $qty || $qty <= 0) {
                    throw ValidationException::withMessages(['items' => 'كمية التشغيلة غير كافية للمرتجع.']);
                }

                $unitCost = (float) ($item['unit_cost'] ?? $batch->unit_cost ?? 0);
                $before = (int) $batch->qty;
                $batch->qty -= $qty;
                $batch->save();

                StockMovement::create([
                    'pharmacy_id' => $invoice->pharmacy_id,
                    'branch_id' => $branchId,
                    'user_id' => $userId,
                    'drug_id' => $batch->drug_id,
                    'stock_batch_id' => $batch->id,
                    'type' => 'purchase_return',
                    'qty_change' => -$qty,
                    'qty_before' => $before,
                    'qty_after' => $before - $qty,
                    'reason' => $reason,
                    'ref' => 'purchase_return '.$return->id,
                ]);

                $purchaseItem = isset($item['purchase_item_id']) ? PurchaseItem::withoutGlobalScopes()->find($item['purchase_item_id']) : null;

                PurchaseReturnItem::create([
                    'purchase_return_id' => $return->id,
                    'purchase_item_id' => $purchaseItem?->id,
                    'drug_id' => $batch->drug_id,
                    'stock_batch_id' => $batch->id,
                    'qty' => $qty,
                    'unit_cost' => $unitCost,
                ]);

                if ($purchaseItem) {
                    $purchaseItem->increment('returned_qty', $qty);
                }

                $amount += $unitCost * $qty;
                $drugIds[] = $batch->drug_id;
            }

            $return->update(['amount' => round($amount, 2)]);
            $this->availability->updateAvailabilityForDrugs($branchId, array_unique($drugIds));

            return $return->load('items');
        });
    }
}
