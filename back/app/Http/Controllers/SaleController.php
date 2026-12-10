<?php

namespace App\Http\Controllers;

use App\Exceptions\InsufficientStockException;
use App\Http\Requests\StoreSaleRequest;
use App\Services\SaleService;
use Illuminate\Validation\ValidationException;

class SaleController extends Controller
{
    public function __construct(protected SaleService $sales) {}

    public function store(StoreSaleRequest $request)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch to create sales.',
            ]);
        }

        try {
            return $this->sales->createSale(
                $branchId,
                $request->input('items'),
                (float) ($request->input('discount') ?? 0)
            );
        } catch (InsufficientStockException $e) {
            throw ValidationException::withMessages([
                'items' => $e->getMessage(),
            ]);
        }
    }

    public function returnSale(int $id)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch to return sales.',
            ]);
        }

        $this->sales->returnSale($branchId, $id);

        return ['ok' => true];
    }
}
