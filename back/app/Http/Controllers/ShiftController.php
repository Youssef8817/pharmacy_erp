<?php

namespace App\Http\Controllers;

use App\Models\CashMovement;
use App\Models\Shift;
use App\Services\CashboxService;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ShiftController extends Controller
{
    public function __construct(protected CashboxService $cashbox) {}

    public function index(Request $r)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        $q = Shift::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->with('user:id,name,email')->latest('id');

        // Cashiers only ever see their own shifts (owner/pharmacist see all).
        if ($r->user()->role === 'cashier') {
            $q->where('user_id', $r->user()->id);
        }

        return $q->paginate(20);
    }

    public function current(Request $r)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        $shift = $this->cashbox->currentShift($pharmacyId, (int) $r->user()->id)
            ?? ($r->user()->role !== 'cashier' ? $this->cashbox->currentShift($pharmacyId) : null);

        return $shift ? array_merge($shift->toArray(), ['summary' => $this->cashbox->shiftSummary($shift)]) : null;
    }

    public function open(Request $r)
    {
        $user = $r->user();
        $data = $r->validate([
            'opening_balance' => 'required|numeric|min:0',
            'notes' => 'nullable|string|max:500',
        ]);

        $shift = $this->cashbox->openShift(
            (int) $user->activePharmacyId(),
            $user->resolveBranchIdForWrite(),
            (int) $user->id,
            (float) $data['opening_balance'],
            $data['notes'] ?? null,
        );

        return response()->json($shift->load('user'), 201);
    }

    public function show(Request $r, Shift $shift)
    {
        $this->authorizeShift($r, $shift);

        return array_merge($shift->toArray(), ['summary' => $this->cashbox->shiftSummary($shift)]);
    }

    public function close(Request $r, Shift $shift)
    {
        $this->authorizeShift($r, $shift);
        $data = $r->validate([
            'actual_cash' => 'required|numeric|min:0',
            'close_notes' => 'nullable|string|max:1000',
        ]);

        return $this->cashbox->closeShift((int) $shift->id, (float) $data['actual_cash'], $data['close_notes'] ?? null);
    }

    public function cashbox(Request $r)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        $movements = CashMovement::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->with('user:id,name')->latest('occurred_at')->latest('id')->limit(100)->get();

        return [
            'balance' => $this->cashbox->balance($pharmacyId),
            'total_in' => (float) CashMovement::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
                ->where(fn ($q) => $q->whereNull('payment_method')->orWhere('payment_method', 'cash'))
                ->where('direction', 'in')->sum('amount'),
            'total_out' => (float) CashMovement::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
                ->where(fn ($q) => $q->whereNull('payment_method')->orWhere('payment_method', 'cash'))
                ->where('direction', 'out')->sum('amount'),
            'shifts_count' => Shift::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->count(),
            'current_shift' => $this->cashbox->currentShift($pharmacyId, (int) $r->user()->id),
            'recent_movements' => $movements,
        ];
    }

    public function manualMovement(Request $r)
    {
        $user = $r->user();
        $data = $r->validate([
            'type' => ['required', Rule::in(['manual_in', 'manual_out'])],
            'amount' => 'required|numeric|min:0.01',
            'notes' => 'nullable|string|max:500',
        ]);

        $pharmacyId = (int) $user->activePharmacyId();
        $shift = $this->cashbox->currentShift($pharmacyId, (int) $user->id);

        $movement = $this->cashbox->record(
            $pharmacyId,
            $user->resolveBranchIdForWrite(),
            $shift?->id,
            (int) $user->id,
            $data['type'],
            $data['type'] === 'manual_in' ? 'in' : 'out',
            (float) $data['amount'],
            'cash',
            null,
            null,
            $data['notes'] ?? null,
        );

        return response()->json($movement, 201);
    }

    private function authorizeShift(Request $r, Shift $shift): void
    {
        if ((int) $shift->pharmacy_id !== (int) $r->user()->activePharmacyId()
            || ($r->user()->role === 'cashier' && (int) $shift->user_id !== (int) $r->user()->id)) {
            abort(403);
        }
    }
}
