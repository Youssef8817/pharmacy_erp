<?php

namespace App\Services;

use App\Models\PharmacyBranch;
use App\Models\StockBatch;
use App\Models\StockMovement;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class StockService
{
    public function __construct(
        protected AvailabilityService $availability,
        protected FefoService $fefo
    ) {}

    public function receive(int $branchId, int $drugId, string $batchNo, string $expiryDate, int $qty): StockBatch
    {
        return DB::transaction(function () use ($branchId, $drugId, $batchNo, $expiryDate, $qty) {
            $branch = PharmacyBranch::find($branchId);
            $pharmacyId = $branch?->pharmacy_id;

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
                'type' => 'receive',
                'qty_change' => $qty,
                'ref' => 'manual',
            ]);

            $this->availability->updateAvailability($branchId, $drugId);

            return $batch;
        });
    }

    public function adjust(int $branchId, int $drugId, int $batchId, int $qtyChange, string $reason): void
    {
        DB::transaction(function () use ($branchId, $drugId, $batchId, $qtyChange, $reason) {
            $batch = StockBatch::where('branch_id', $branchId)
                ->where('id', $batchId)
                ->lockForUpdate()
                ->first();

            if (! $batch) {
                throw ValidationException::withMessages([
                    'batch_id' => 'Stock batch not found.',
                ]);
            }

            $newQty = $batch->qty + $qtyChange;
            if ($newQty < 0) {
                throw ValidationException::withMessages([
                    'qty_change' => 'Adjustment would result in negative quantity.',
                ]);
            }

            $batch->qty = $newQty;
            $batch->save();

            $branch = PharmacyBranch::find($branchId);
            $pharmacyId = $branch?->pharmacy_id;

            StockMovement::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'drug_id' => $drugId,
                'stock_batch_id' => $batch->id,
                'type' => 'adjustment',
                'qty_change' => $qtyChange,
                'ref' => $reason,
            ]);

            $this->availability->updateAvailability($branchId, $drugId);
        });
    }

    public function getLowStock(int $branchId, int $threshold = 5): Collection
    {
        return StockBatch::where('branch_id', $branchId)
            ->select('drug_id')
            ->selectRaw('SUM(qty) as total')
            ->groupBy('drug_id')
            ->having('total', '<', $threshold)
            ->get();
    }

    public function getNearExpiry(int $branchId, int $days = 90): Collection
    {
        return StockBatch::where('branch_id', $branchId)
            ->where('expiry_date', '<=', now()->addDays($days)->toDateString())
            ->where('qty', '>', 0)
            ->orderBy('expiry_date')
            ->get();
    }
}
