<?php

namespace App\Http\Controllers;

use App\Http\Requests\AdjustStockRequest;
use App\Http\Requests\ReceiveStockRequest;
use App\Services\FefoService;
use App\Services\StockService;
use Illuminate\Validation\ValidationException;

class StockController extends Controller
{
    public function __construct(
        protected StockService $stock,
        protected FefoService $fefo
    ) {}

    public function receive(ReceiveStockRequest $request)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch to receive stock.',
            ]);
        }

        return $this->stock->receive(
            $branchId,
            $request->input('drug_id'),
            $request->input('batch_no'),
            $request->input('expiry_date'),
            $request->input('qty')
        );
    }

    public function adjust(AdjustStockRequest $request)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch to adjust stock.',
            ]);
        }

        $this->stock->adjust(
            $branchId,
            $request->input('drug_id'),
            $request->input('batch_id'),
            $request->input('qty_change'),
            $request->input('reason')
        );

        return ['ok' => true];
    }

    public function fefo(int $drugId)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch.',
            ]);
        }

        return $this->fefo->getFirstBatch($branchId, $drugId);
    }

    public function lowStock()
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch.',
            ]);
        }

        return $this->stock->getLowStock($branchId);
    }

    public function nearExpiry()
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch.',
            ]);
        }

        return $this->stock->getNearExpiry($branchId);
    }
}
