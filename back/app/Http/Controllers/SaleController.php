<?php

namespace App\Http\Controllers;

use App\Exceptions\InsufficientStockException;
use App\Http\Requests\StoreSaleRequest;
use App\Models\Pharmacy;
use App\Models\Sale;
use App\Services\CashboxService;
use App\Services\SaleService;
use App\Support\Period;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class SaleController extends Controller
{
    public function __construct(
        protected SaleService $sales,
        protected CashboxService $cashbox,
    ) {}

    public function index(Request $r)
    {
        [$from, $to] = Period::resolve($r);
        $q = Sale::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->whereBetween('created_at', [$from, $to])
            ->with(['items.drug:id,name_ar,name_en', 'user:id,name'])
            ->latest('id');
        if ($search = $r->query('q')) {
            $q->where('id', $search);
        }
        if ($method = $r->query('payment_method')) {
            $q->where('payment_method', $method);
        }

        return $q->paginate(20);
    }

    public function show(Request $r, Sale $sale)
    {
        if ((int) $sale->pharmacy_id !== (int) $r->user()->activePharmacyId()) {
            // Owner may view any owned pharmacy invoice via its items too.
            if (! $r->user()->canAccessPharmacy((int) $sale->pharmacy_id)) {
                abort(403);
            }
        }

        return $sale->load(['items.drug', 'user', 'returns.items']);
    }

    public function store(StoreSaleRequest $request)
    {
        $user = $request->user();
        $pharmacyId = (int) $user->activePharmacyId();

        if (! $pharmacyId) {
            throw ValidationException::withMessages(['pharmacy' => 'المستخدم غير مرتبط بصيدلية.']);
        }

        $pharmacy = Pharmacy::find($pharmacyId);

        // Idempotent replay: return the original invoice even if the
        // shift has since closed (the sale already succeeded once).
        $clientRequestId = $request->input('client_request_id') ? (string) $request->input('client_request_id') : null;
        if ($clientRequestId) {
            $existing = Sale::withoutGlobalScopes()
                ->where('pharmacy_id', $pharmacyId)
                ->where('client_request_id', $clientRequestId)
                ->first();
            if ($existing) {
                return $existing->load('items');
            }
        }

        $method = $request->input('payment_method', 'cash');

        // Shift policy: cash sales need an open shift. Cashiers are always
        // gated; other roles are gated when the pharmacy enables it
        // (require_shift_for_pos, default true in Settings for new pharmacies).
        $shiftId = $request->input('shift_id') ? (int) $request->input('shift_id') : null;
        if (! $shiftId) {
            $shiftId = $this->cashbox->currentShift($pharmacyId, (int) $user->id)?->id;
        }
        $shiftRequired = $method !== 'card'
            && ($user->role === 'cashier' || ($pharmacy?->setting('require_shift_for_pos', false) === true));
        if ($shiftRequired && ! $shiftId) {
            throw ValidationException::withMessages(['shift' => 'افتح وردية أولاً قبل البيع النقدي.']);
        }

        // Pharmacy discount cap (server-side, settings-driven).
        $discount = (float) ($request->input('discount') ?? 0);
        $maxPercent = $pharmacy?->setting('max_discount_percent');
        $subtotal = (float) $this->sales->calculateTotals($request->input('items'))['subtotal'];
        if ($maxPercent !== null && (float) $maxPercent < 100 && $subtotal > 0) {
            if ($discount > $subtotal * ((float) $maxPercent / 100)) {
                throw ValidationException::withMessages(['discount' => 'الخصم يتجاوز الحد المسموح ('.$maxPercent.'%).']);
            }
        }

        // Tax is server-authoritative: computed from the pharmacy tax rate,
        // never accepted as an arbitrary client value.
        $taxRate = (float) ($pharmacy?->setting('tax_rate') ?? 0);
        $taxAmount = $subtotal > 0 ? round($subtotal * $taxRate / 100, 2) : 0;

        try {
            return $this->sales->createSale(
                $pharmacyId,
                $request->input('items'),
                $discount,
                [
                    'method' => $method,
                    'cash_amount' => $request->input('cash_amount'),
                    'card_amount' => $request->input('card_amount'),
                ],
                (int) $user->id,
                $shiftId,
                $clientRequestId,
                $user->role,
                $taxAmount,
            );
        } catch (InsufficientStockException $e) {
            throw ValidationException::withMessages(['items' => $e->getMessage()]);
        }
    }

    /** Legacy full-return endpoint; granular returns live in ReturnController. */
    public function returnSale(Request $request, int $id)
    {
        $user = $request->user('sanctum');
        $pharmacyId = (int) $user->activePharmacyId();

        if (! $pharmacyId) {
            throw ValidationException::withMessages(['pharmacy' => 'المستخدم غير مرتبط بصيدلية.']);
        }

        $this->sales->returnSale($pharmacyId, $id, (int) $user->id);

        return ['ok' => true];
    }
}
