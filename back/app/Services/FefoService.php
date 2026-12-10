<?php

namespace App\Services;

use App\Exceptions\InsufficientStockException;
use App\Models\StockBatch;
use Illuminate\Support\Collection;

class FefoService
{
    public function pickBatches(int $branchId, int $drugId, int $qty): Collection
    {
        $batches = StockBatch::where('branch_id', $branchId)
            ->where('drug_id', $drugId)
            ->where('qty', '>', 0)
            ->where('expiry_date', '>=', now()->toDateString())
            ->orderBy('expiry_date')
            ->orderBy('id')
            ->lockForUpdate()
            ->get();

        $result = collect();
        $remaining = $qty;

        foreach ($batches as $batch) {
            if ($remaining <= 0) {
                break;
            }
            $take = min($batch->qty, $remaining);
            $result->push((object) [
                'batch' => $batch,
                'take' => $take,
            ]);
            $remaining -= $take;
        }

        if ($remaining > 0) {
            throw new InsufficientStockException(
                "Insufficient stock for drug {$drugId}. Requested {$qty}, available ".($qty - $remaining)
            );
        }

        return $result;
    }

    public function getTotalAvailable(int $branchId, int $drugId): int
    {
        return StockBatch::where('branch_id', $branchId)
            ->where('drug_id', $drugId)
            ->where('qty', '>', 0)
            ->where('expiry_date', '>=', now()->toDateString())
            ->sum('qty');
    }

    public function getFirstBatch(int $branchId, int $drugId): ?StockBatch
    {
        return StockBatch::where('branch_id', $branchId)
            ->where('drug_id', $drugId)
            ->where('qty', '>', 0)
            ->where('expiry_date', '>=', now()->toDateString())
            ->orderBy('expiry_date')
            ->orderBy('id')
            ->first();
    }
}
