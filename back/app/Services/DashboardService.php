<?php

namespace App\Services;

use App\Models\CashMovement;
use App\Models\Drug;
use App\Models\Expense;
use App\Models\Pharmacy;
use App\Models\PurchaseInvoice;
use App\Models\Reservation;
use App\Models\Sale;
use App\Models\SaleReturn;
use App\Models\StockBatch;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Read-side aggregates. Always scoped by explicit pharmacy_id with
 * global scopes removed — an Owner may aggregate across pharmacies,
 * and the ERP scope (active branch) must never silently leak in.
 */
class DashboardService
{
    public function __construct(protected CashboxService $cashbox) {}

    public function forPharmacy(int $pharmacyId, Carbon $from, Carbon $to): array
    {
        $salesQ = fn () => Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to]);
        $expQ = fn () => Expense::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween(DB::raw('DATE(expense_date)'), [$from->toDateString(), $to->toDateString()]);

        $totalSales = (float) $salesQ()->sum('total');
        $cogs = (float) $salesQ()->sum('cogs');
        $gross = round($totalSales - $cogs, 2);
        $expenses = (float) $expQ()->sum('amount');
        $invoiceCount = $salesQ()->count();

        // Daily series + previous-period comparison.
        $days = (int) $from->diffInDays($to) + 1;
        $prevFrom = (clone $from)->subDays($days);
        $prevTo = (clone $from)->subSecond();
        $prevSales = (float) Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$prevFrom, $prevTo])->sum('total');

        $daily = Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])
            ->selectRaw('DATE(created_at) as day, SUM(total) as total, COUNT(*) as invoices')
            ->groupBy('day')->orderBy('day')->get()
            ->map(fn ($r) => [
                'day' => $r->day,
                'total' => round((float) $r->total, 2),
                'invoices' => (int) $r->invoices,
            ])->values();

        // Inventory health.
        $batches = StockBatch::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId);
        $totalQty = (int) (clone $batches)->where('expiry_date', '>=', today())->sum('qty');
        $stockValue = (float) (clone $batches)->where('qty', '>', 0)->get()
            ->sum(fn ($b) => $b->qty * (float) ($b->unit_cost ?? 0));
        $perDrug = (clone $batches)->where('expiry_date', '>=', today())
            ->select('drug_id')->selectRaw('SUM(qty) as total')
            ->groupBy('drug_id')->get()->keyBy('drug_id');
        $minStocks = Drug::withoutGlobalScopes()->whereIn('id', $perDrug->keys())->pluck('min_stock', 'id');
        $lowCount = 0;
        foreach ($perDrug as $drugId => $row) {
            $min = (int) ($minStocks[$drugId] ?? 5);
            if ((int) $row->total > 0 && (int) $row->total < max($min, 1)) {
                $lowCount++;
            }
        }
        $nearExpiry = (clone $batches)->where('qty', '>', 0)
            ->whereBetween('expiry_date', [today(), today()->addDays(30)])->count();
        $expired = (clone $batches)->where('qty', '>', 0)->where('expiry_date', '<', today())->count();

        $openShift = $this->cashbox->currentShift($pharmacyId);
        $shiftSummary = $openShift ? $this->cashbox->shiftSummary($openShift) : null;

        // Weekday series (Sat–Fri) for this week vs last week, independent of the period filter.
        $weekStart = now()->startOfWeek(Carbon::SATURDAY);
        $dayKeys = [6 => 'sat', 0 => 'sun', 1 => 'mon', 2 => 'tue', 3 => 'wed', 4 => 'thu', 5 => 'fri'];
        $weekly = ['this_week' => array_fill_keys($dayKeys, 0.0), 'last_week' => array_fill_keys($dayKeys, 0.0)];
        Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [(clone $weekStart)->subWeek(), now()])
            ->get(['created_at', 'total'])
            ->each(function ($s) use (&$weekly, $weekStart, $dayKeys) {
                $bucket = $s->created_at->gte($weekStart) ? 'this_week' : 'last_week';
                $weekly[$bucket][$dayKeys[$s->created_at->dayOfWeek]] += (float) $s->total;
            });
        $weeklySales = collect($weekly)->map(fn ($days, $period) => ['period' => $period]
            + array_map(fn ($v) => round($v, 2), $days))->values();

        $cashTotal = (float) $salesQ()->sum('cash_amount');
        $cardTotal = (float) $salesQ()->sum('card_amount');
        $paidTotal = $cashTotal + $cardTotal;
        $paymentMethods = collect([
            ['method' => 'cash', 'label' => 'نقدي', 'amount' => round($cashTotal, 2), 'color' => 'teal'],
            ['method' => 'card', 'label' => 'بطاقة', 'amount' => round($cardTotal, 2), 'color' => 'sky'],
        ])->map(fn ($m) => $m + ['fraction' => $paidTotal > 0 ? round($m['amount'] / $paidTotal, 4) : 0])->values();

        $activeReservations = Reservation::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereIn('status', ['pending', 'accepted'])->count();

        return [
            'period' => ['from' => $from->toIso8601String(), 'to' => $to->toIso8601String()],
            'kpis' => [
                'total_sales' => round($totalSales, 2),
                'cogs' => round($cogs, 2),
                'gross_profit' => $gross,
                'expenses' => round($expenses, 2),
                'operating_result' => round($gross - $expenses, 2),
                'invoices_count' => $invoiceCount,
                'average_invoice' => $invoiceCount ? round($totalSales / $invoiceCount, 2) : 0,
                'previous_sales' => round($prevSales, 2),
                'sales_change_percent' => $prevSales > 0 ? round(($totalSales - $prevSales) / $prevSales * 100, 2) : null,
            ],
            'daily_sales' => $daily,
            'weekly_sales' => $weeklySales,
            'payment_methods' => $paymentMethods,
            'active_reservations' => $activeReservations,
            'inventory' => [
                'products_count' => $perDrug->count(),
                'total_qty' => $totalQty,
                'stock_value_at_cost' => round($stockValue, 2),
                'low_stock_count' => $lowCount,
                'near_expiry_30d_count' => $nearExpiry,
                'expired_count' => $expired,
            ],
            'current_shift' => $openShift ? [
                'id' => $openShift->id,
                'user_id' => $openShift->user_id,
                'cashier_name' => $openShift->user?->name,
                'opening_balance' => (float) $openShift->opening_balance,
                'cash_sales' => $shiftSummary['cash_sales'] ?? 0,
                'card_sales' => $shiftSummary['card_sales'] ?? 0,
                'expected_cash' => $shiftSummary['expected_cash'] ?? 0,
                'opened_at' => $openShift->opened_at?->toIso8601String(),
            ] : null,
            'cashbox_balance' => $this->cashbox->balance($pharmacyId),
            'recent' => [
                'sales' => $salesQ()->with('items.drug')->latest()->limit(5)->get(),
                'purchases' => PurchaseInvoice::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->with('supplier')->latest()->limit(5)->get(),
                'expenses' => $expQ()->latest('expense_date')->limit(5)->get(),
                'returns' => SaleReturn::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->latest()->limit(5)->get(),
            ],
            'updated_at' => now()->toIso8601String(),
        ];
    }

    /** Owner workspace: totals across all owned pharmacies + comparison. */
    public function ownerWorkspace(array $pharmacyIds, Carbon $from, Carbon $to): array
    {
        $pharmacies = Pharmacy::withoutGlobalScopes()->whereIn('id', $pharmacyIds)->get();
        $totalSales = 0.0;
        $totalCogs = 0.0;
        $comparison = [];

        foreach ($pharmacies as $pharmacy) {
            $sales = (float) Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacy->id)
                ->whereBetween('created_at', [$from, $to])->sum('total');
            $cogs = (float) Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacy->id)
                ->whereBetween('created_at', [$from, $to])->sum('cogs');
            $expenses = (float) Expense::withoutGlobalScopes()->where('pharmacy_id', $pharmacy->id)
                ->whereBetween(DB::raw('DATE(expense_date)'), [$from->toDateString(), $to->toDateString()])->sum('amount');
            $totalSales += $sales;
            $totalCogs += $cogs;
            $comparison[] = [
                'pharmacy_id' => $pharmacy->id,
                'name' => $pharmacy->name,
                'status' => $pharmacy->status ?? 'active',
                'sales' => round($sales, 2),
                'cogs' => round($cogs, 2),
                'gross_profit' => round($sales - $cogs, 2),
                'expenses' => round($expenses, 2),
                'operating_result' => round($sales - $cogs - $expenses, 2),
                'invoices_count' => Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacy->id)
                    ->whereBetween('created_at', [$from, $to])->count(),
            ];
        }

        $totalExpenses = (float) Expense::withoutGlobalScopes()->whereIn('pharmacy_id', $pharmacyIds)
            ->whereBetween(DB::raw('DATE(expense_date)'), [$from->toDateString(), $to->toDateString()])->sum('amount');
        $gross = round($totalSales - $totalCogs, 2);

        return [
            'pharmacies_count' => $pharmacies->count(),
            'active_pharmacies_count' => $pharmacies->where('status', '!=', 'suspended')->count(),
            'total_sales' => round($totalSales, 2),
            'cogs' => round($totalCogs, 2),
            'gross_profit' => $gross,
            'expenses' => round($totalExpenses, 2),
            'operating_result' => round($gross - $totalExpenses, 2),
            'comparison' => $comparison,
            'period' => ['from' => $from->toIso8601String(), 'to' => $to->toIso8601String()],
        ];
    }
}
