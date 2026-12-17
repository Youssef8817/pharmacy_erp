<?php

namespace App\Services;

use App\Models\CashMovement;
use App\Models\Expense;
use App\Models\PharmacyBranch;
use App\Models\Sale;
use App\Models\SaleReturn;
use App\Models\Shift;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class CashboxService
{
    /** Cash-only balance: card movements are tracked but never enter the drawer. */
    public function balance(int $pharmacyId, ?int $branchId = null): float
    {
        $q = CashMovement::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->where(fn ($q) => $q->whereNull('payment_method')->orWhere('payment_method', 'cash'));
        if ($branchId) {
            $q->where(fn ($w) => $w->where('branch_id', $branchId)->orWhereNull('branch_id'));
        }

        $in = (float) $q->where('direction', 'in')->sum('amount');
        $out = (float) CashMovement::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->where(fn ($w) => $w->whereNull('payment_method')->orWhere('payment_method', 'cash'))
            ->when($branchId, fn ($w) => $w->where(fn ($x) => $x->where('branch_id', $branchId)->orWhereNull('branch_id')))
            ->where('direction', 'out')->sum('amount');

        return round($in - $out, 2);
    }

    public function record(
        int $pharmacyId,
        ?int $branchId,
        ?int $shiftId,
        ?int $userId,
        string $type,
        string $direction,
        float $amount,
        string $paymentMethod = 'cash',
        ?string $refType = null,
        ?int $refId = null,
        ?string $notes = null,
    ): ?CashMovement {
        if (bccomp((string) $amount, '0', 2) === 0) {
            return null;
        }

        return CashMovement::create([
            'pharmacy_id' => $pharmacyId,
            'branch_id' => $branchId,
            'shift_id' => $shiftId,
            'user_id' => $userId,
            'type' => $type,
            'direction' => $direction,
            'amount' => $amount,
            'payment_method' => $paymentMethod,
            'ref_type' => $refType,
            'ref_id' => $refId,
            'notes' => $notes,
            'occurred_at' => now(),
        ]);
    }

    public function currentShift(int $pharmacyId, ?int $userId = null): ?Shift
    {
        return Shift::withoutGlobalScopes()
            ->where('pharmacy_id', $pharmacyId)
            ->where('status', 'open')
            ->when($userId, fn ($q) => $q->where('user_id', $userId))
            ->orderByDesc('id')
            ->first();
    }

    public function openShift(int $pharmacyId, ?int $branchId, int $userId, float $openingBalance, ?string $notes = null): Shift
    {
        return DB::transaction(function () use ($pharmacyId, $branchId, $userId, $openingBalance, $notes) {
            if ($this->currentShift($pharmacyId, $userId)) {
                throw ValidationException::withMessages(['shift' => 'توجد وردية مفتوحة بالفعل لهذا المستخدم. أغلقها أولاً.']);
            }

            $shift = Shift::create([
                'pharmacy_id' => $pharmacyId,
                'branch_id' => $branchId,
                'user_id' => $userId,
                'opening_balance' => $openingBalance,
                'status' => 'open',
                'opened_at' => now(),
                'close_notes' => $notes,
            ]);

            // Opening float enters the ledger so pharmacy balance == cash on hand.
            $this->record($pharmacyId, $branchId, $shift->id, $userId, 'opening', 'in', $openingBalance, 'cash', Shift::class, $shift->id, $notes);

            return $shift;
        });
    }

    /** Live totals for an open (or closed) shift, computed server-side. */
    public function shiftSummary(Shift $shift): array
    {
        $cashMovements = CashMovement::withoutGlobalScopes()->where('shift_id', $shift->id)
            ->where(fn ($q) => $q->whereNull('payment_method')->orWhere('payment_method', 'cash'));
        $cashIn = (float) (clone $cashMovements)->where('direction', 'in')->sum('amount');
        $cashOut = (float) (clone $cashMovements)->where('direction', 'out')->sum('amount');

        $sales = Sale::withoutGlobalScopes()->where('shift_id', $shift->id);
        $cashSales = (float) (clone $sales)->sum('cash_amount');
        $cardSales = (float) (clone $sales)->sum('card_amount');
        $refunds = (float) SaleReturn::withoutGlobalScopes()->where('shift_id', $shift->id)->sum('refund_amount');
        $expenses = (float) Expense::withoutGlobalScopes()->where('shift_id', $shift->id)
            ->where('payment_method', 'cash')->sum('amount');

        return [
            'shift' => $shift,
            'cash_sales' => $cashSales,
            'card_sales' => $cardSales,
            'refunds_cash' => $refunds,
            'expenses_cash' => $expenses,
            'cash_in_manual' => (float) CashMovement::withoutGlobalScopes()->where('shift_id', $shift->id)->where('type', 'manual_in')->sum('amount'),
            'cash_out_manual' => (float) CashMovement::withoutGlobalScopes()->where('shift_id', $shift->id)->where('type', 'manual_out')->sum('amount'),
            // Expected drawer = ledger net for this shift (opening included).
            'expected_cash' => round($cashIn - $cashOut, 2),
            'movements_count' => (clone $cashMovements)->count(),
        ];
    }

    public function closeShift(int $shiftId, float $actualCash, ?string $notes = null): Shift
    {
        return DB::transaction(function () use ($shiftId, $actualCash, $notes) {
            $shift = Shift::withoutGlobalScopes()->whereKey($shiftId)->lockForUpdate()->firstOrFail();
            if ($shift->status !== 'open') {
                throw ValidationException::withMessages(['shift' => 'الوردية مغلقة بالفعل.']);
            }

            $summary = $this->shiftSummary($shift);
            $expected = (float) $summary['expected_cash'];
            $difference = round($actualCash - $expected, 2);

            if (bccomp((string) $difference, '0', 2) !== 0 && trim((string) $notes) === '') {
                throw ValidationException::withMessages([
                    'close_notes' => 'سبب الفرق مطلوب عند وجود فرق بين الرصيد المتوقع والفعلي.',
                ]);
            }

            $shift->update([
                'cash_sales' => $summary['cash_sales'],
                'card_sales' => $summary['card_sales'],
                'refunds' => $summary['refunds_cash'],
                'expenses_total' => $summary['expenses_cash'],
                'cash_in' => (float) CashMovement::withoutGlobalScopes()->where('shift_id', $shift->id)->where('direction', 'in')->where(fn ($q) => $q->whereNull('payment_method')->orWhere('payment_method', 'cash'))->sum('amount'),
                'cash_out' => (float) CashMovement::withoutGlobalScopes()->where('shift_id', $shift->id)->where('direction', 'out')->where(fn ($q) => $q->whereNull('payment_method')->orWhere('payment_method', 'cash'))->sum('amount'),
                'expected_cash' => $expected,
                'actual_cash' => $actualCash,
                'difference' => $difference,
                'status' => 'closed',
                'closed_at' => now(),
                'close_notes' => $notes ? trim(($shift->close_notes ? $shift->close_notes."\n" : '').$notes) : $shift->close_notes,
            ]);

            // Reconcile ledger to counted cash (shortage/overage adjustment).
            if (bccomp((string) $difference, '0', 2) !== 0) {
                $this->record(
                    (int) $shift->pharmacy_id, $shift->branch_id ? (int) $shift->branch_id : null,
                    $shift->id, (int) $shift->user_id,
                    $difference < 0 ? 'manual_out' : 'manual_in',
                    $difference < 0 ? 'out' : 'in',
                    abs($difference), 'cash', Shift::class, $shift->id,
                    'تسوية فرق إغلاق وردية',
                );
            }

            return $shift->fresh();
        });
    }

    public function pharmacyIdForBranch(?int $branchId): ?int
    {
        return $branchId ? PharmacyBranch::find($branchId)?->pharmacy_id : null;
    }
}
