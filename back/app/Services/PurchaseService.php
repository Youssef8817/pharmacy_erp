<?php

namespace App\Services;

use App\Models\PharmacyBranch;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class PurchaseService
{
    public function __construct(
        protected AvailabilityService $availability,
        protected StockService $stock
    ) {}

    public function createInvoice(int $branchId, ?int $supplierId, array $items): PurchaseInvoice
    {
        return DB::transaction(function () use ($branchId, $supplierId, $items) {
            $branch = PharmacyBranch::find($branchId);
            $pharmacyId = $branch?->pharmacy_id;

            $invoice = PurchaseInvoice::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'supplier_id' => $supplierId,
                'total' => 0,
            ]);

            $total = 0;
            $drugIds = [];

            foreach ($items as $item) {
                $drugId = $item['drug_id'];
                $qty = $item['qty'];
                $unitCost = $item['unit_cost'] ?? 0;
                $batchNo = $item['batch_no'] ?? 'B'.time().'-'.$drugId;
                $expiryDate = $item['expiry_date'];

                if (! $expiryDate) {
                    throw ValidationException::withMessages([
                        'items.*.expiry_date' => 'Expiry date is required for each item.',
                    ]);
                }

                PurchaseItem::create([
                    'purchase_invoice_id' => $invoice->id,
                    'branch_id' => $branchId,
                    'drug_id' => $drugId,
                    'qty' => $qty,
                    'unit_cost' => $unitCost,
                ]);

                $batch = StockBatch::create([
                    'pharmacy_id' => $pharmacyId,
                    'branch_id' => $branchId,
                    'drug_id' => $drugId,
                    'batch_no' => $batchNo,
                    'expiry_date' => $expiryDate,
                    'qty' => $qty,
                ]);

                StockMovement::create([
                    'pharmacy_id' => $pharmacyId,
                    'branch_id' => $branchId,
                    'drug_id' => $drugId,
                    'stock_batch_id' => $batch->id,
                    'type' => 'purchase',
                    'qty_change' => $qty,
                    'ref' => 'invoice '.$invoice->id,
                ]);

                $total += $unitCost * $qty;
                $drugIds[] = $drugId;
            }

            $invoice->update([
                'total' => $total,
                'received_at' => now(),
            ]);

            // Update availability for all purchased drugs
            $this->availability->updateAvailabilityForDrugs($branchId, array_unique($drugIds));

            return $invoice->load('items');
        });
    }
}
