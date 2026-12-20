<?php

namespace App\Services;

use App\Exceptions\InsufficientStockException;
use App\Models\StockBatch;
use Illuminate\Support\Collection;

class FefoService
{
    public function pickBatches(int $pharmacyId, int $drugId, int $qty): Collection
    {
        $batches = StockBatch::where('pharmacy_id', $pharmacyId)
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

    public function getTotalAvailable(int $pharmacyId, int $drugId): int
    {
        return StockBatch::where('pharmacy_id', $pharmacyId)
            ->where('drug_id', $drugId)
            ->where('qty', '>', 0)
            ->where('expiry_date', '>=', now()->toDateString())
            ->sum('qty');
    }

    public function getFirstBatch(int $pharmacyId, int $drugId): ?StockBatch
    {
        return StockBatch::where('pharmacy_id', $pharmacyId)
            ->where('drug_id', $drugId)
            ->where('qty', '>', 0)
            ->where('expiry_date', '>=', now()->toDateString())
            ->orderBy('expiry_date')
            ->orderBy('id')
            ->first();
    }
}
