<?php

namespace App\Http\Controllers;

use App\Http\Requests\StorePurchaseRequest;
use App\Services\PurchaseService;
use Illuminate\Validation\ValidationException;

class PurchaseController extends Controller
{
    public function __construct(protected PurchaseService $purchase) {}

    public function store(StorePurchaseRequest $request)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch to create purchase.',
            ]);
        }

        return $this->purchase->createInvoice(
            $branchId,
            $request->input('supplier_id'),
            $request->input('items')
        );
    }
}
