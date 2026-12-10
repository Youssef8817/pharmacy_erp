<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreSupplierRequest;
use App\Models\Supplier;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class SupplierController extends Controller
{
    public function index()
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch.',
            ]);
        }

        return Supplier::where('branch_id', $branchId)->get();
    }

    public function store(StoreSupplierRequest $request)
    {
        $user = auth()->user();
        $branchId = $user->branch_id;

        if (! $branchId) {
            throw ValidationException::withMessages([
                'branch' => 'User must be assigned to a branch to create supplier.',
            ]);
        }

        return Supplier::create(array_merge($request->validated(), ['branch_id' => $branchId]));
    }

    public function show(Supplier $supplier)
    {
        return $supplier;
    }

    public function update(Request $r, Supplier $supplier)
    {
        $supplier->update($r->only('name', 'phone', 'email', 'address'));

        return $supplier;
    }

    public function destroy(Supplier $supplier)
    {
        $supplier->delete();

        return response()->json(['ok' => true]);
    }
}
