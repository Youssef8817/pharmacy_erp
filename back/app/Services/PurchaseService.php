<?php

namespace App\Services;

use App\Models\PharmacyBranch;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\SupplierPayment;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class PurchaseService
{
    public function __construct(
        protected AvailabilityService $availability,
        protected StockService $stock,
        protected CashboxService $cashbox,
    ) {}

    /**
     * Atomic receiving: invoice + items + batches (with cost/expiry) +
     * ledger movements + availability + optional payment to supplier.
     * Server computes totals: subtotal - discount + tax.
     */
    public function createInvoice(int $branchId, ?int $supplierId, array $items, array $meta = [], ?int $userId = null, ?int $shiftId = null): PurchaseInvoice
    {
        return DB::transaction(function () use ($branchId, $supplierId, $items, $meta, $userId, $shiftId) {
            $branch = PharmacyBranch::find($branchId);
            $pharmacyId = $branch?->pharmacy_id;

            $invoice = PurchaseInvoice::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'supplier_id' => $supplierId,
                'invoice_no' => $meta['invoice_no'] ?? null,
                'invoice_date' => $meta['invoice_date'] ?? null,
                'total' => 0,
                'notes' => $meta['notes'] ?? null,
            ]);

            $subtotal = 0;
            $drugIds = [];

            foreach ($items as $item) {
                $drugId = $item['drug_id'];
                $qty = (int) $item['qty'];
                $unitCost = (float) ($item['unit_cost'] ?? 0);
                $batchNo = $item['batch_no'] ?? 'B'.time().'-'.$drugId;
                $expiryDate = $item['expiry_date'] ?? null;

                if (! $expiryDate) {
                    throw ValidationException::withMessages(['items.*.expiry_date' => 'Expiry date is required for each item.']);
                }

                $batch = StockBatch::create([
                    'pharmacy_id' => $pharmacyId,
                    'branch_id' => $branchId,
                    'supplier_id' => $supplierId,
                    'drug_id' => $drugId,
                    'batch_no' => $batchNo,
                    'production_date' => $item['production_date'] ?? null,
                    'expiry_date' => $expiryDate,
                    'qty' => $qty,
                    'initial_qty' => $qty,
                    'unit_cost' => $unitCost,
                ]);

                PurchaseItem::create([
                    'purchase_invoice_id' => $invoice->id,
                    'branch_id' => $branchId,
                    'drug_id' => $drugId,
                    'stock_batch_id' => $batch->id,
                    'batch_no' => $batchNo,
                    'expiry_date' => $expiryDate,
                    'qty' => $qty,
                    'unit_cost' => $unitCost,
                ]);

                StockMovement::create([
                    'pharmacy_id' => $pharmacyId,
                    'branch_id' => $branchId,
                    'user_id' => $userId,
                    'drug_id' => $drugId,
                    'stock_batch_id' => $batch->id,
                    'type' => 'purchase',
                    'qty_change' => $qty,
                    'qty_before' => 0,
                    'qty_after' => $qty,
                    'ref' => 'invoice '.$invoice->id,
                ]);

                $subtotal += $unitCost * $qty;
                $drugIds[] = $drugId;
            }

            $discount = (float) ($meta['discount'] ?? 0);
            $tax = (float) ($meta['tax_amount'] ?? $meta['tax'] ?? 0);
            if ($discount < 0 || $discount > $subtotal) {
                throw ValidationException::withMessages(['discount' => 'الخصم غير صحيح.']);
            }
            $total = round(max(0, $subtotal - $discount + $tax), 2);

            $paid = (float) ($meta['paid_amount'] ?? 0);
            $paid = min(max(0, $paid), $total);
            $paymentMethod = $meta['payment_method'] ?? ($paid > 0 ? 'cash' : null);
            $status = $paid <= 0 ? 'received' : ($paid >= $total ? 'paid' : 'partially_paid');

            $invoice->update([
                'total' => $total,
                'discount' => $discount,
                'tax_amount' => $tax,
                'paid_amount' => $paid,
                'payment_method' => $paymentMethod,
                'status' => $status,
                'received_at' => now(),
            ]);

            if ($paid > 0 && $supplierId) {
                $payment = SupplierPayment::create([
                    'pharmacy_id' => $pharmacyId,
                    'branch_id' => $branchId,
                    'shift_id' => $shiftId,
                    'supplier_id' => $supplierId,
                    'purchase_invoice_id' => $invoice->id,
                    'user_id' => $userId,
                    'amount' => $paid,
                    'payment_date' => $meta['invoice_date'] ?? now()->toDateString(),
                    'payment_method' => $paymentMethod === 'card' ? 'card' : 'cash',
                    'notes' => 'دفعة عند الشراء '.$invoice->id,
                ]);
                $this->cashbox->record((int) $pharmacyId, $branchId, $shiftId, $userId, 'supplier_payment', 'out', $paid, $payment->payment_method, SupplierPayment::class, $payment->id, 'purchase '.$invoice->id);
            }

            $this->availability->updateAvailabilityForDrugs($branchId, array_unique($drugIds));

            return $invoice->load(['items', 'supplier']);
        });
    }
}
