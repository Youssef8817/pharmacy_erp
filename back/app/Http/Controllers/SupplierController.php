<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreSupplierRequest;
use App\Models\PurchaseInvoice;
use App\Models\Supplier;
use App\Services\FinancialService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class SupplierController extends Controller
{
    public function __construct(protected FinancialService $financials) {}

    public function index(Request $r)
    {
        $suppliers = Supplier::withoutGlobalScopes()
            ->where('pharmacy_id', $r->user()->activePharmacyId())
            ->orderBy('name')->get();

        return $suppliers->map(function ($s) {
            $s->total_purchases = round((float) PurchaseInvoice::withoutGlobalScopes()->where('supplier_id', $s->id)->sum('total'), 2);
            $s->balance = $this->financials->supplierBalance($s);
            $s->paid = round($s->total_purchases + (float) ($s->opening_balance ?? 0) - $s->balance, 2);

            return $s;
        });
    }

    public function store(StoreSupplierRequest $request)
    {
        $user = $request->user();

        return Supplier::create(array_merge($request->validated(), [
            'pharmacy_id' => $user->activePharmacyId(),
            'branch_id' => $user->resolveBranchIdForWrite(),
        ]));
    }

    public function show(Request $r, Supplier $supplier)
    {
        if (! $r->user()->canAccessPharmacy((int) $supplier->pharmacy_id)) {
            abort(403);
        }

        return [
            'supplier' => $supplier,
            'balance' => $this->financials->supplierBalance($supplier),
            'total_purchases' => (float) PurchaseInvoice::withoutGlobalScopes()->where('supplier_id', $supplier->id)->sum('total'),
            'purchases' => PurchaseInvoice::withoutGlobalScopes()->where('supplier_id', $supplier->id)->latest()->limit(10)->get(),
        ];
    }

    public function statement(Request $r, Supplier $supplier)
    {
        if (! $r->user()->canAccessPharmacy((int) $supplier->pharmacy_id)) {
            abort(403);
        }

        return $this->financials->supplierStatement($supplier);
    }

    public function update(Request $r, Supplier $supplier)
    {
        $data = $r->validate([
            'name' => 'sometimes|string|max:255',
            'phone' => 'nullable|string|max:50',
            'email' => 'nullable|email|max:255',
            'address' => 'nullable|string|max:500',
            'tax_id' => 'nullable|string|max:50',
            'contact_person' => 'nullable|string|max:255',
            'notes' => 'nullable|string|max:1000',
            'status' => 'nullable|in:active,suspended',
        ]);
        $supplier->update($data);

        return $supplier;
    }

    public function destroy(Supplier $supplier)
    {
        if (PurchaseInvoice::withoutGlobalScopes()->where('supplier_id', $supplier->id)->exists()) {
            throw ValidationException::withMessages(['supplier' => 'لا يمكن حذف مورد له فواتير شراء. عطّله بدلاً من حذفه.']);
        }
        $supplier->delete();

        return response()->json(['ok' => true]);
    }
}
