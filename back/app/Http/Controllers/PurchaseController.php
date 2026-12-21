<?php

namespace App\Http\Controllers;

use App\Http\Requests\StorePurchaseRequest;
use App\Models\PurchaseInvoice;
use App\Services\PurchaseService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class PurchaseController extends Controller
{
    public function __construct(protected PurchaseService $purchase) {}

    public function index(Request $r)
    {
        $q = PurchaseInvoice::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with('supplier:id,name')->withCount('items')->latest('id');
        if ($supplierId = $r->query('supplier_id')) {
            $q->where('supplier_id', $supplierId);
        }
        if ($search = $r->query('q')) {
            $q->where(fn ($w) => $w->where('invoice_no', 'like', "%$search%")->orWhere('id', $search));
        }

        $page = $q->paginate(20);
        $page->getCollection()->each(function ($inv) {
            $inv->remaining = round((float) $inv->total - (float) ($inv->paid_amount ?? 0), 2);
        });

        return $page;
    }

    public function show(Request $r, PurchaseInvoice $purchase)
    {
        if (! $r->user()->canAccessPharmacy((int) $purchase->pharmacy_id)) {
            abort(403);
        }
        $purchase->remaining = round((float) $purchase->total - (float) ($purchase->paid_amount ?? 0), 2);

        return $purchase->load(['supplier', 'items.drug', 'items.batch']);
    }

    public function store(StorePurchaseRequest $request)
    {
        $user = $request->user();
        $pharmacyId = (int) $user->activePharmacyId();

        if (! $pharmacyId) {
            throw ValidationException::withMessages(['pharmacy' => 'المستخدم غير مرتبط بصيدلية.']);
        }

        return $this->purchase->createInvoice(
            $pharmacyId,
            $request->input('supplier_id'),
            $request->input('items'),
            [
                'invoice_no' => $request->input('invoice_no'),
                'invoice_date' => $request->input('invoice_date'),
                'discount' => (float) ($request->input('discount') ?? 0),
                'tax_amount' => (float) ($request->input('tax_amount') ?? 0),
                'paid_amount' => (float) ($request->input('paid_amount') ?? 0),
                'payment_method' => $request->input('payment_method'),
                'notes' => $request->input('notes'),
            ],
            (int) $user->id,
            $request->input('shift_id')
                ? (int) $request->input('shift_id')
                : app(\App\Services\CashboxService::class)->currentShift($pharmacyId, (int) $user->id)?->id,
        );
    }
}
