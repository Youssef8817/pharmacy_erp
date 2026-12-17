<?php

namespace App\Http\Controllers;

use App\Models\PurchaseReturn;
use App\Models\SaleReturn;
use App\Services\CashboxService;
use App\Services\ReturnService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class ReturnController extends Controller
{
    public function __construct(
        protected ReturnService $returns,
        protected CashboxService $cashbox,
    ) {}

    public function customerIndex(Request $r)
    {
        return SaleReturn::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with(['sale:id,total,status', 'items.drug:id,name_ar,name_en', 'user:id,name'])
            ->latest()->paginate(20);
    }

    public function customerShow(Request $r, SaleReturn $return)
    {
        return $return->load(['sale.items.drug', 'items.drug', 'user']);
    }

    public function customerStore(Request $r)
    {
        $user = $r->user();
        $data = $r->validate([
            'sale_id' => 'required|exists:sales,id',
            'reason' => 'nullable|string|max:500',
            'refund_method' => 'nullable|in:cash,card',
            'items' => 'required|array|min:1',
            'items.*.sale_item_id' => 'required|exists:sale_items,id',
            'items.*.qty' => 'required|integer|min:1',
            'items.*.condition' => 'nullable|in:sellable,inspect,damaged',
        ]);

        $branchId = $user->resolveBranchIdForWrite();
        if (! $branchId) {
            throw ValidationException::withMessages(['branch' => 'لا توجد صيدلية نشطة.']);
        }

        $pharmacyId = (int) $user->activePharmacyId();
        $shiftId = $this->cashbox->currentShift($pharmacyId, (int) $user->id)?->id;

        $return = $this->returns->createCustomerReturn(
            $branchId,
            (int) $data['sale_id'],
            $data['items'],
            $data['reason'] ?? null,
            $data['refund_method'] ?? 'cash',
            (int) $user->id,
            $shiftId,
        );

        return response()->json($return, 201);
    }

    public function supplierIndex(Request $r)
    {
        return PurchaseReturn::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with(['supplier:id,name', 'purchaseInvoice:id,invoice_no,total', 'items.drug:id,name_ar'])
            ->latest()->paginate(20);
    }

    public function supplierStore(Request $r)
    {
        $user = $r->user();
        $data = $r->validate([
            'purchase_invoice_id' => 'required|exists:purchase_invoices,id',
            'reason' => 'nullable|string|max:500',
            'items' => 'required|array|min:1',
            'items.*.drug_id' => 'required|exists:drugs,id',
            'items.*.stock_batch_id' => 'required|exists:stock_batches,id',
            'items.*.qty' => 'required|integer|min:1',
            'items.*.purchase_item_id' => 'nullable|exists:purchase_items,id',
        ]);

        $branchId = $user->resolveBranchIdForWrite();
        if (! $branchId) {
            throw ValidationException::withMessages(['branch' => 'لا توجد صيدلية نشطة.']);
        }

        $return = $this->returns->createSupplierReturn(
            $branchId,
            (int) $data['purchase_invoice_id'],
            $data['items'],
            $data['reason'] ?? null,
            (int) $user->id,
        );

        return response()->json($return, 201);
    }
}
