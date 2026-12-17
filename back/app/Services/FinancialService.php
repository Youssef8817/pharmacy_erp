<?php

namespace App\Services;

use App\Models\CashMovement;
use App\Models\Expense;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseReturn;
use App\Models\Sale;
use App\Models\SaleReturn;
use App\Models\Supplier;
use App\Models\SupplierPayment;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class FinancialService
{
    public function __construct(protected CashboxService $cashbox) {}

    public function summary(int $pharmacyId, Carbon $from, Carbon $to): array
    {
        $sales = (float) Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])->sum('total');
        $cogs = (float) Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])->sum('cogs');
        $returns = (float) SaleReturn::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])->sum('refund_amount');
        $cogsReversed = (float) SaleReturn::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])->sum('cogs_reversed');
        $expensesByCategory = Expense::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween(DB::raw('DATE(expense_date)'), [$from->toDateString(), $to->toDateString()])
            ->selectRaw('category, SUM(amount) as total')->groupBy('category')->pluck('total', 'category');
        $expenses = (float) $expensesByCategory->sum();
        $supplierPaid = (float) SupplierPayment::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween(DB::raw('DATE(payment_date)'), [$from->toDateString(), $to->toDateString()])->sum('amount');

        $gross = round($sales - $cogs, 2);

        return [
            'total_sales' => round($sales, 2),
            'sales_returns' => round($returns, 2),
            'net_sales' => round($sales - $returns, 2),
            'cogs' => round($cogs, 2),
            'cogs_reversed' => round($cogsReversed, 2),
            'gross_profit' => $gross,
            'gross_margin_percent' => $sales > 0 ? round($gross / $sales * 100, 2) : 0,
            'expenses' => round($expenses, 2),
            'expenses_by_category' => $expensesByCategory->map(fn ($v) => round((float) $v, 2)),
            'operating_result_estimate' => round($gross - $expenses, 2),
            'paid_to_suppliers' => round($supplierPaid, 2),
            'suppliers_due' => round($this->totalSuppliersDue($pharmacyId), 2),
            'cashbox_balance' => $this->cashbox->balance($pharmacyId),
            'note' => 'نتيجة تشغيلية تقديرية — ليست صافي ربح محاسبياً (النظام ليس دفتر أستاذ عام).',
        ];
    }

    public function totalSuppliersDue(int $pharmacyId): float
    {
        return Supplier::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->get()
            ->sum(fn ($s) => $this->supplierBalance($s));
    }

    /** Payable = opening + purchases - payments - purchase returns. */
    public function supplierBalance(Supplier $supplier): float
    {
        $purchases = (float) PurchaseInvoice::withoutGlobalScopes()->where('supplier_id', $supplier->id)->sum('total');
        $payments = (float) SupplierPayment::withoutGlobalScopes()->where('supplier_id', $supplier->id)->sum('amount');
        $returns = (float) PurchaseReturn::withoutGlobalScopes()->where('supplier_id', $supplier->id)->sum('amount');

        return round((float) ($supplier->opening_balance ?? 0) + $purchases - $payments - $returns, 2);
    }

    public function supplierStatement(Supplier $supplier): array
    {
        $events = collect();
        $events->push(['date' => $supplier->created_at, 'kind' => 'opening', 'label' => 'رصيد افتتاحي', 'amount' => (float) ($supplier->opening_balance ?? 0), 'ref_id' => $supplier->id]);

        PurchaseInvoice::withoutGlobalScopes()->where('supplier_id', $supplier->id)->get()
            ->each(fn ($i) => $events->push(['date' => $i->created_at, 'kind' => 'purchase', 'label' => 'فاتورة شراء #'.$i->id, 'amount' => (float) $i->total, 'ref_id' => $i->id]));
        SupplierPayment::withoutGlobalScopes()->where('supplier_id', $supplier->id)->get()
            ->each(fn ($p) => $events->push(['date' => $p->created_at, 'kind' => 'payment', 'label' => 'دفعة مورد', 'amount' => -(float) $p->amount, 'ref_id' => $p->id]));
        PurchaseReturn::withoutGlobalScopes()->where('supplier_id', $supplier->id)->get()
            ->each(fn ($r) => $events->push(['date' => $r->created_at, 'kind' => 'purchase_return', 'label' => 'مرتجع مورد #'.$r->id, 'amount' => -(float) $r->amount, 'ref_id' => $r->id]));

        $sorted = $events->sortBy(fn ($e) => $e['date'])->values();
        $running = 0.0;
        $statement = $sorted->map(function ($e) use (&$running) {
            $running = round($running + $e['amount'], 2);

            return [...$e, 'date' => $e['date']?->toIso8601String(), 'amount' => round($e['amount'], 2), 'running_balance' => $running];
        });

        return ['supplier' => $supplier, 'balance' => $this->supplierBalance($supplier), 'statement' => $statement];
    }

    public function cashStatement(int $pharmacyId, Carbon $from, Carbon $to): Collection
    {
        return CashMovement::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('occurred_at', [$from, $to])
            ->orderBy('occurred_at')->orderBy('id')
            ->with('user:id,name')
            ->get();
    }
}
