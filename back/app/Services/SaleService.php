<?php

namespace App\Services;

use App\Models\Drug;
use App\Models\PharmacyBranch;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SaleService
{
    public function __construct(
        protected AvailabilityService $availability,
        protected FefoService $fefo
    ) {}

    public function createSale(int $branchId, array $items, float $discount = 0): Sale
    {
        $branch = PharmacyBranch::find($branchId);
        $pharmacyId = $branch?->pharmacy_id;

        return DB::transaction(function () use ($branchId, $pharmacyId, $items, $discount) {
            $sale = Sale::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'total' => 0,
                'discount' => $discount,
            ]);

            $subtotal = 0;
            $drugIds = [];

            foreach ($items as $item) {
                $drugId = $item['drug_id'];
                $qty = $item['qty'];

                if ($qty <= 0) {
                    throw ValidationException::withMessages([
                        'items.*.qty' => 'Quantity must be positive.',
                    ]);
                }

                // Get available stock using FEFO
                $batches = $this->fefo->pickBatches($branchId, $drugId, $qty);

                $drug = Drug::findOrFail($drugId);
                $unitPrice = $drug->price;

                foreach ($batches as $batchTake) {
                    $batch = $batchTake->batch;
                    $take = $batchTake->take;

                    $batch->qty -= $take;
                    $batch->save();

                    SaleItem::create([
                        'sale_id' => $sale->id,
                        'drug_id' => $drugId,
                        'stock_batch_id' => $batch->id,
                        'qty' => $take,
                        'unit_price' => $unitPrice,
                    ]);

                    StockMovement::create([
                        'pharmacy_id' => $pharmacyId,
                        'branch_id' => $branchId,
                        'drug_id' => $drugId,
                        'stock_batch_id' => $batch->id,
                        'type' => 'sale',
                        'qty_change' => -$take,
                        'ref' => 'sale '.$sale->id,
                    ]);
                }

                $subtotal += $unitPrice * $qty;
                $drugIds[] = $drugId;
            }

            // Validate discount
            if ($discount < 0) {
                throw ValidationException::withMessages([
                    'discount' => 'Discount cannot be negative.',
                ]);
            }
            if ($discount > $subtotal) {
                throw ValidationException::withMessages([
                    'discount' => 'Discount cannot exceed subtotal.',
                ]);
            }

            $total = max(0, $subtotal - $discount);
            $sale->update([
                'total' => $total,
                'discount' => $discount,
            ]);

            // Update availability for all sold drugs
            $this->availability->updateAvailabilityForDrugs($branchId, array_unique($drugIds));

            return $sale->load('items');
        });
    }

    public function returnSale(int $branchId, int $saleId): void
    {
        $sale = Sale::where('branch_id', $branchId)->findOrFail($saleId);

        DB::transaction(function () use ($sale, $branchId) {
            $branch = PharmacyBranch::find($branchId);
            $pharmacyId = $branch?->pharmacy_id;

            $drugIds = [];

            foreach ($sale->items as $item) {
                $batch = StockBatch::find($item->stock_batch_id);

                if ($batch) {
                    $batch->qty += $item->qty;
                    $batch->save();
                }

                StockMovement::create([
                    'pharmacy_id' => $sale->pharmacy_id,
                    'branch_id' => $branchId,
                    'drug_id' => $item->drug_id,
                    'stock_batch_id' => $item->stock_batch_id,
                    'type' => 'return',
                    'qty_change' => $item->qty,
                    'ref' => 'return sale '.$sale->id,
                ]);

                $drugIds[] = $item->drug_id;
            }

            $this->availability->updateAvailabilityForDrugs($branchId, array_unique($drugIds));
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
