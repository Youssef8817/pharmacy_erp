<?php

namespace App\Http\Controllers;

use App\Models\ActivityLog;
use App\Models\Expense;
use App\Services\CashboxService;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ExpenseController extends Controller
{
    public function __construct(protected CashboxService $cashbox) {}

    public function index(Request $r)
    {
        $q = Expense::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with('user:id,name')->orderByDesc('expense_date')->orderByDesc('id');
        if ($cat = $r->query('category')) {
            $q->where('category', $cat);
        }
        if ($from = $r->query('from')) {
            $q->whereDate('expense_date', '>=', $from);
        }
        if ($to = $r->query('to')) {
            $q->whereDate('expense_date', '<=', $to);
        }

        return $q->paginate(20);
    }

    public function store(Request $r)
    {
        $user = $r->user();
        $data = $r->validate([
            'category' => ['required', Rule::in(Expense::CATEGORIES)],
            'amount' => 'required|numeric|min:0.01',
            'description' => 'nullable|string|max:500',
            'payment_method' => ['nullable', Rule::in(['cash', 'card'])],
            'expense_date' => 'required|date',
            'attachment_url' => 'nullable|string|max:500',
            'shift_id' => ['nullable', Rule::exists('shifts', 'id')
                ->where('pharmacy_id', (int) $user->activePharmacyId())->where('status', 'open')],
        ]);

        $pharmacyId = (int) $user->activePharmacyId();
        $shiftId = $data['shift_id'] ?? $this->cashbox->currentShift($pharmacyId, (int) $user->id)?->id;

        $expense = Expense::create([
            'pharmacy_id' => $pharmacyId,
            'shift_id' => $shiftId,
            'user_id' => $user->id,
            'category' => $data['category'],
            'amount' => $data['amount'],
            'description' => $data['description'] ?? null,
            'payment_method' => $data['payment_method'] ?? 'cash',
            'expense_date' => $data['expense_date'],
            'attachment_url' => $data['attachment_url'] ?? null,
        ]);

        $this->cashbox->record($pharmacyId, $shiftId, (int) $user->id, 'expense', 'out', (float) $data['amount'], $expense->payment_method, Expense::class, $expense->id, $data['description'] ?? null);
        ActivityLog::record($pharmacyId, (int) $user->id, 'expense.created', Expense::class, $expense->id, ['amount' => $data['amount'], 'category' => $data['category']]);

        return response()->json($expense->load('user'), 201);
    }

    public function show(Request $r, Expense $expense)
    {
        return $expense;
    }

    public function update(Request $r, Expense $expense)
    {
        $data = $r->validate([
            'category' => ['sometimes', Rule::in(Expense::CATEGORIES)],
            'amount' => 'sometimes|numeric|min:0.01',
            'description' => 'nullable|string|max:500',
            'payment_method' => ['sometimes', Rule::in(['cash', 'card'])],
            'expense_date' => 'sometimes|date',
            'attachment_url' => 'nullable|string|max:500',
        ]);

        // Amount changes are reconciled with a compensating cash movement —
        // the original ledger entry is never edited in place.
        if (isset($data['amount']) && bccomp((string) $data['amount'], (string) $expense->amount, 2) !== 0) {
            $diff = round((float) $data['amount'] - (float) $expense->amount, 2);
            $this->cashbox->record(
                (int) $expense->pharmacy_id, $expense->shift_id, (int) $r->user()->id,
                $diff > 0 ? 'expense' : 'manual_in',
                $diff > 0 ? 'out' : 'in',
                abs($diff), $expense->payment_method, Expense::class, $expense->id,
                'تصحيح مبلغ مصروف (الفرق '.$diff.')',
            );
        }

        $expense->update($data);

        return $expense->fresh()->load('user');
    }

    // Deliberately no destroy(): expenses are approved financial records.
}
