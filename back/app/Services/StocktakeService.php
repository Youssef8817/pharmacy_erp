<?php

namespace App\Services;

use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\Stocktake;
use App\Models\StocktakeItem;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class StocktakeService
{
    public function __construct(protected AvailabilityService $availability) {}

    /** Snapshot system quantities per batch. Partial = given drug ids only. */
    public function create(int $pharmacyId, ?int $branchId, ?int $userId, string $type = 'full', ?array $drugIds = null, ?string $notes = null): Stocktake
    {
        return DB::transaction(function () use ($pharmacyId, $branchId, $userId, $type, $drugIds, $notes) {
            $stocktake = Stocktake::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'user_id' => $userId,
                'type' => $type,
                'status' => 'draft',
                'notes' => $notes,
            ]);

            $batches = StockBatch::withoutGlobalScopes()
                ->when($branchId, fn ($q) => $q->where('branch_id', $branchId))
                ->where('pharmacy_id', $pharmacyId)
                ->when($drugIds, fn ($q) => $q->whereIn('drug_id', $drugIds))
                ->orderBy('drug_id')->orderBy('expiry_date')
                ->get();

            foreach ($batches as $batch) {
                StocktakeItem::create([
                    'stocktake_id' => $stocktake->id,
                    'drug_id' => $batch->drug_id,
                    'stock_batch_id' => $batch->id,
                    'system_qty' => (int) $batch->qty,
                ]);
            }

            return $stocktake->load('items');
        });
    }

    /** $counts: [{stocktake_item_id, actual_qty, reason?}] */
    public function recordCounts(int $stocktakeId, array $counts): Stocktake
    {
        return DB::transaction(function () use ($stocktakeId, $counts) {
            $stocktake = Stocktake::withoutGlobalScopes()->whereKey($stocktakeId)->lockForUpdate()->firstOrFail();
            if ($stocktake->status === 'approved' || $stocktake->status === 'cancelled') {
                throw ValidationException::withMessages(['status' => 'لا يمكن تعديل جرد معتمد أو ملغي.']);
            }

            foreach ($counts as $count) {
                $item = StocktakeItem::withoutGlobalScopes()
                    ->whereKey($count['stocktake_item_id'])
                    ->where('stocktake_id', $stocktake->id)
                    ->firstOrFail();
                $actual = (int) $count['actual_qty'];
                $diff = $actual - (int) $item->system_qty;
                $unitCost = $item->batch ? (float) $item->batch->unit_cost : 0;

                $item->update([
                    'actual_qty' => $actual,
                    'difference' => $diff,
                    'cost_value' => round($diff * $unitCost, 2),
                    'reason' => $count['reason'] ?? $item->reason,
                ]);
            }

            if ($stocktake->status === 'draft') {
                $stocktake->update(['status' => 'reviewed']);
            }

            return $stocktake->load('items');
        });
    }

    /**
     * Approval is the ONLY moment stock changes: one ledger movement per
     * differing batch, with before/after quantities.
     */
    public function approve(int $stocktakeId, ?int $approverId): Stocktake
    {
        return DB::transaction(function () use ($stocktakeId, $approverId) {
            $stocktake = Stocktake::withoutGlobalScopes()->whereKey($stocktakeId)->lockForUpdate()->firstOrFail();
            if ($stocktake->status === 'approved') {
                throw ValidationException::withMessages(['status' => 'الجرد معتمد بالفعل.']);
            }
            if ($stocktake->status === 'cancelled') {
                throw ValidationException::withMessages(['status' => 'الجرد ملغي.']);
            }

            $drugIds = [];

            foreach ($stocktake->items as $item) {
                if ($item->actual_qty === null || ! $item->stock_batch_id) {
                    continue;
                }
                $batch = StockBatch::withoutGlobalScopes()->whereKey($item->stock_batch_id)->lockForUpdate()->first();
                if (! $batch) {
                    continue;
                }
                $before = (int) $batch->qty;
                $diff = (int) $item->actual_qty - $before;
                if ($diff === 0) {
                    continue;
                }
                $batch->qty = (int) $item->actual_qty;
                $batch->save();

                StockMovement::create([
                    'pharmacy_id' => $stocktake->pharmacy_id,
                    'branch_id' => $stocktake->branch_id,
                    'user_id' => $approverId,
                    'drug_id' => $item->drug_id,
                    'stock_batch_id' => $batch->id,
                    'type' => 'stocktake',
                    'qty_change' => $diff,
                    'qty_before' => $before,
                    'qty_after' => (int) $batch->qty,
                    'reason' => $item->reason ?? 'اعتماد جرد',
                    'ref' => 'stocktake '.$stocktake->id,
                ]);

                $drugIds[] = $item->drug_id;
            }

            $stocktake->update([
                'status' => 'approved',
                'approved_by' => $approverId,
                'approved_at' => now(),
            ]);

            if ($stocktake->branch_id) {
                $this->availability->updateAvailabilityForDrugs((int) $stocktake->branch_id, array_unique($drugIds));
            }

            return $stocktake->load('items');
        });
    }

    public function cancel(int $stocktakeId): Stocktake
    {
        $stocktake = Stocktake::withoutGlobalScopes()->findOrFail($stocktakeId);
        if ($stocktake->status === 'approved') {
            throw ValidationException::withMessages(['status' => 'لا يمكن إلغاء جرد معتمد.']);
        }
        $stocktake->update(['status' => 'cancelled']);

        return $stocktake;
    }
}
