<?php

namespace App\Http\Controllers;

use App\Models\Drug;
use App\Models\PurchaseInvoice;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Services\FinancialService;
use App\Support\Period;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ReportController extends Controller
{
    public function __construct(protected FinancialService $financials) {}

    private function pharmacyId(Request $r): int
    {
        return (int) ($r->user()->activePharmacyId() ?? $r->user()->pharmacy_id);
    }

    private function csvResponse(string $filename, array $headers, iterable $rows): StreamedResponse
    {
        return response()->streamDownload(function () use ($headers, $rows) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF"); // UTF-8 BOM so Excel renders Arabic correctly.
            fputcsv($out, $headers);
            foreach ($rows as $row) {
                fputcsv($out, $row);
            }
            fclose($out);
        }, $filename, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    // ---------- Legacy endpoints (kept for compatibility) ----------

    public function salesToday(Request $r)
    {
        return Sale::withoutGlobalScopes()->where('pharmacy_id', $this->pharmacyId($r))->whereDate('created_at', today())->get();
    }

    public function salesMonth(Request $r)
    {
        return Sale::withoutGlobalScopes()->where('pharmacy_id', $this->pharmacyId($r))->whereMonth('created_at', now()->month)->get();
    }

    public function lowStock(Request $r)
    {
        return StockBatch::withoutGlobalScopes()->where('pharmacy_id', $this->pharmacyId($r))->select('drug_id')->selectRaw('SUM(qty) as total')->groupBy('drug_id')->having('total', '<', 5)->get();
    }

    public function nearExpiry(Request $r)
    {
        return StockBatch::withoutGlobalScopes()->where('pharmacy_id', $this->pharmacyId($r))->where('expiry_date', '<=', now()->addDays(90))->where('qty', '>', 0)->orderBy('expiry_date')->get();
    }

    public function topSelling(Request $r)
    {
        $ph = $this->pharmacyId($r);

        return SaleItem::withoutGlobalScopes()->whereHas('sale', fn ($q) => $q->where('pharmacy_id', $ph))->select('drug_id')->selectRaw('SUM(qty) as total')->groupBy('drug_id')->orderByDesc('total')->limit(10)->get();
    }

    public function itemMovement(Request $r, $drugId)
    {
        return StockMovement::withoutGlobalScopes()->where('pharmacy_id', $this->pharmacyId($r))->where('drug_id', $drugId)->orderByDesc('created_at')->get();
    }

    // ---------- V2 reports (period, search, sort, export) ----------

    public function sales(Request $r)
    {
        [$from, $to] = Period::resolve($r);
        $pharmacyId = $this->pharmacyId($r);
        $sales = Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])->with('user:id,name')->latest('id')->get();

        $byEmployee = $sales->groupBy('user_id')->map(fn ($g) => [
            'user_id' => $g->first()->user_id,
            'cashier_name' => $g->first()->user?->name,
            'invoices' => $g->count(),
            'total' => round((float) $g->sum('total'), 2),
        ])->values()->sortByDesc('total')->values();

        if ($r->query('export') === 'csv') {
            return $this->csvResponse('sales-report.csv', ['رقم الفاتورة', 'التاريخ', 'الكاشير', 'الإجمالي', 'الخصم', 'الدفع'], $sales->map(fn ($s) => [$s->id, $s->created_at, $s->user?->name, $s->total, $s->discount, $s->payment_method]));
        }

        return [
            'total_sales' => round((float) $sales->sum('total'), 2),
            'invoices_count' => $sales->count(),
            'average_invoice' => $sales->count() ? round((float) $sales->sum('total') / $sales->count(), 2) : 0,
            'by_employee' => $byEmployee,
            'sales' => $sales,
        ];
    }

    public function profit(Request $r)
    {
        [$from, $to] = Period::resolve($r);
        $summary = $this->financials->summary($this->pharmacyId($r), $from, $to);
        if ($r->query('export') === 'csv') {
            return $this->csvResponse('profit-report.csv', ['البند', 'القيمة'], [
                ['المبيعات', $summary['total_sales']],
                ['تكلفة البضاعة المباعة', $summary['cogs']],
                ['مجمل الربح', $summary['gross_profit']],
                ['هامش الربح %', $summary['gross_margin_percent']],
                ['المصروفات التشغيلية', $summary['expenses']],
                ['النتيجة التشغيلية التقديرية', $summary['operating_result_estimate']],
            ]);
        }

        return $summary;
    }

    public function inventory(Request $r)
    {
        $pharmacyId = $this->pharmacyId($r);
        $batches = StockBatch::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->with('drug')->get();
        $rows = $batches->groupBy('drug_id')->map(function ($group) {
            $sellable = $group->where('expiry_date', '>=', today());
            $drug = $group->first()->drug;

            return [
                'drug_id' => (int) $group->first()->drug_id,
                'name_ar' => $drug?->name_ar,
                'qty' => (int) $sellable->sum('qty'),
                'stock_value' => round((float) $sellable->sum(fn ($b) => $b->qty * (float) ($b->unit_cost ?? 0)), 2),
                'min_stock' => (int) ($drug?->min_stock ?? 5),
                'status' => ((int) $sellable->sum('qty')) <= 0 ? 'out' : (((int) $sellable->sum('qty')) < max((int) ($drug?->min_stock ?? 5), 1) ? 'low' : 'in_stock'),
            ];
        })->values();
        if ($status = $r->query('status')) {
            $rows = $rows->where('status', $status)->values();
        }

        if ($r->query('export') === 'csv') {
            return $this->csvResponse('inventory-report.csv', ['المنتج', 'الكمية', 'القيمة بالتكلفة', 'الحالة'], $rows->map(fn ($x) => [$x['name_ar'], $x['qty'], $x['stock_value'], $x['status']]));
        }

        return ['products' => $rows, 'stock_value_at_cost' => round((float) $rows->sum('stock_value'), 2)];
    }

    public function expiry(Request $r)
    {
        $days = (int) $r->query('days', 90);
        $pharmacyId = $this->pharmacyId($r);
        $expired = StockBatch::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->where('qty', '>', 0)
            ->where('expiry_date', '<', today())->with('drug')->orderBy('expiry_date')->get();
        $near = StockBatch::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->where('qty', '>', 0)
            ->whereBetween('expiry_date', [today(), today()->addDays($days)])->with('drug')->orderBy('expiry_date')->get();

        if ($r->query('export') === 'csv') {
            $all = $expired->concat($near);

            return $this->csvResponse('expiry-report.csv', ['المنتج', 'التشغيلة', 'الصلاحية', 'الكمية', 'القيمة بالتكلفة', 'الحالة'], $all->map(fn ($b) => [$b->drug?->name_ar, $b->batch_no, $b->expiry_date?->toDateString(), $b->qty, round($b->qty * (float) ($b->unit_cost ?? 0), 2), $b->expiry_date < today() ? 'منتهي' : 'قريب الانتهاء']));
        }

        return ['expired' => $expired, 'near_expiry' => $near, 'days' => $days];
    }

    public function purchases(Request $r)
    {
        [$from, $to] = Period::resolve($r);
        $pharmacyId = $this->pharmacyId($r);
        $invoices = PurchaseInvoice::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)
            ->whereBetween('created_at', [$from, $to])->with('supplier:id,name')->latest('id')->get();

        if ($r->query('export') === 'csv') {
            return $this->csvResponse('purchases-report.csv', ['رقم الفاتورة', 'المورد', 'الإجمالي', 'المدفوع', 'المتبقي'], $invoices->map(fn ($i) => [$i->id, $i->supplier?->name, $i->total, $i->paid_amount, round((float) $i->total - (float) ($i->paid_amount ?? 0), 2)]));
        }

        return [
            'total_purchases' => round((float) $invoices->sum('total'), 2),
            'total_paid' => round((float) $invoices->sum('paid_amount'), 2),
            'total_remaining' => round((float) $invoices->sum(fn ($i) => (float) $i->total - (float) ($i->paid_amount ?? 0)), 2),
            'by_supplier' => $invoices->groupBy('supplier_id')->map(fn ($g) => [
                'supplier_id' => $g->first()->supplier_id,
                'supplier_name' => $g->first()->supplier?->name,
                'total' => round((float) $g->sum('total'), 2),
                'paid' => round((float) $g->sum('paid_amount'), 2),
            ])->values()->sortByDesc('total')->values(),
            'purchases' => $invoices,
        ];
    }
}
