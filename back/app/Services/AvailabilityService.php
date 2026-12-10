<?php

namespace App\Services;

use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\PharmacyBranch;
use App\Models\StockBatch;

class AvailabilityService
{
    public const THRESHOLD = 10;

    public function computeStatus(int $totalQty): string
    {
        if ($totalQty <= 0) {
            return 'out';
        }
        if ($totalQty < self::THRESHOLD) {
            return 'low';
        }

        return 'in_stock';
    }

    public function computeStatusForDrug(int $branchId, int $drugId): string
    {
        $total = StockBatch::where('branch_id', $branchId)
            ->where('drug_id', $drugId)
            ->where('expiry_date', '>=', now()->toDateString())
            ->sum('qty');

        return $this->computeStatus($total);
    }

    public function getPrice(int $drugId): float
    {
        return Drug::find($drugId)?->price ?? 0.0;
    }

    public function updateAvailability(int $branchId, int $drugId): bool
    {
        $status = $this->computeStatusForDrug($branchId, $drugId);
        $price = $this->getPrice($drugId);

        $previous = AvailabilityState::where('branch_id', $branchId)
            ->where('drug_id', $drugId)
            ->first();

        $previousStatus = $previous?->status;
        $previousPrice = $previous?->price;

        // Only update if status or price changed
        if ($previousStatus === $status && $previousPrice == $price) {
            return false;
        }

        $branch = PharmacyBranch::find($branchId);
        $pharmacyId = $branch?->pharmacy_id;

        if ($previous) {
            $previous->update([
                'previous_status' => $previousStatus,
                'status' => $status,
                'price' => $price,
            ]);
        } else {
            AvailabilityState::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'drug_id' => $drugId,
                'status' => $status,
                'price' => $price,
                'previous_status' => null,
            ]);
        }

        return $previousStatus !== $status || $previousPrice != $price;
    }

    public function updateAvailabilityForDrugs(int $branchId, array $drugIds): array
    {
        $changed = [];

        foreach ($drugIds as $drugId) {
            $statusChanged = $this->updateAvailability($branchId, $drugId);
            if ($statusChanged) {
                $changed[] = $drugId;
            }
        }

        return $changed;
    }

    public function getAvailabilityState(int $branchId, int $drugId): ?AvailabilityState
    {
        return AvailabilityState::where('branch_id', $branchId)
            ->where('drug_id', $drugId)
            ->first();
    }
}
