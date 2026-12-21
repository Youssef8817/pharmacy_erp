<?php

namespace App\Http\Controllers;

use App\Models\ActivityLog;
use App\Models\PurchaseInvoice;
use App\Models\Supplier;
use App\Models\SupplierPayment;
use App\Services\CashboxService;
use App\Services\FinancialService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class SupplierPaymentController extends Controller
{
    public function __construct(
        protected CashboxService $cashbox,
        protected FinancialService $financials,
    ) {}

    public function index(Request $r)
    {
        $q = SupplierPayment::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with(['supplier:id,name', 'user:id,name'])->latest('payment_date')->latest('id');
        if ($supplierId = $r->query('supplier_id')) {
            $q->where('supplier_id', $supplierId);
        }

        return $q->paginate(20);
    }

    public function store(Request $r)
    {
        $user = $r->user();
        $data = $r->validate([
            'supplier_id' => 'required|exists:suppliers,id',
            'purchase_invoice_id' => 'nullable|exists:purchase_invoices,id',
            'amount' => 'required|numeric|min:0.01',
            'payment_date' => 'required|date',
            'payment_method' => 'nullable|in:cash,card',
            'notes' => 'nullable|string|max:500',
            'shift_id' => ['nullable', \Illuminate\Validation\Rule::exists('shifts', 'id')
                ->where('pharmacy_id', (int) $user->activePharmacyId())->where('status', 'open')],
        ]);

        $supplier = Supplier::withoutGlobalScopes()->findOrFail($data['supplier_id']);
        if ((int) $supplier->pharmacy_id !== (int) $user->activePharmacyId()) {
            abort(403);
        }

        $balance = $this->financials->supplierBalance($supplier);
        if ((float) $data['amount'] > $balance + 0.005) {
            throw ValidationException::withMessages(['amount' => 'المبلغ يتجاوز المستحق للمورد ('.$balance.').']);
        }

        $pharmacyId = (int) $user->activePharmacyId();
        $shiftId = $data['shift_id'] ?? $this->cashbox->currentShift($pharmacyId, (int) $user->id)?->id;
        $method = $data['payment_method'] ?? 'cash';

        $payment = SupplierPayment::create([
            'pharmacy_id' => $pharmacyId,
            'shift_id' => $shiftId,
            'supplier_id' => $supplier->id,
            'purchase_invoice_id' => $data['purchase_invoice_id'] ?? null,
            'user_id' => $user->id,
            'amount' => $data['amount'],
            'payment_date' => $data['payment_date'],
            'payment_method' => $method,
            'notes' => $data['notes'] ?? null,
        ]);

        $this->cashbox->record($pharmacyId, $shiftId, (int) $user->id, 'supplier_payment', 'out', (float) $data['amount'], $method, SupplierPayment::class, $payment->id, $data['notes'] ?? null);

        if (! empty($data['purchase_invoice_id'])) {
            $invoice = PurchaseInvoice::withoutGlobalScopes()->find($data['purchase_invoice_id']);
            if ($invoice) {
                $paid = min((float) $invoice->total, (float) $invoice->paid_amount + (float) $data['amount']);
                $invoice->update([
                    'paid_amount' => $paid,
                    'status' => $paid >= (float) $invoice->total ? 'paid' : 'partially_paid',
                ]);
            }
        }

        ActivityLog::record($pharmacyId, (int) $user->id, 'supplier_payment.created', SupplierPayment::class, $payment->id, ['amount' => $data['amount'], 'supplier_id' => $supplier->id]);

        return response()->json($payment->load(['supplier', 'user']), 201);
    }
}
