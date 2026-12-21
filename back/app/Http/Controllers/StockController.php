<?php

namespace App\Http\Controllers;

use App\Http\Requests\AdjustStockRequest;
use App\Http\Requests\ReceiveStockRequest;
use App\Models\Drug;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Services\FefoService;
use App\Services\StockService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class StockController extends Controller
{
    public function __construct(
        protected StockService $stock,
        protected FefoService $fefo
    ) {}

    /** Product-level stock table (qty, avg cost, price, status). */
    public function overview(Request $r)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        $batches = StockBatch::withoutGlobalScopes()->where('pharmacy_id', $pharmacyId)->get();
        $byDrug = $batches->groupBy('drug_id');
        $drugs = Drug::withoutGlobalScopes()->whereIn('id', $byDrug->keys())->get()->keyBy('id');

        $rows = $byDrug->map(function ($drugBatches, $drugId) use ($drugs, $pharmacyId) {
            $sellable = $drugBatches->where('expiry_date', '>=', today());
            $qty = (int) $sellable->sum('qty');
            $value = (float) $sellable->sum(fn ($b) => $b->qty * (float) ($b->unit_cost ?? 0));
            $drug = $drugs[$drugId] ?? null;
            $min = (int) ($drug?->min_stock ?? 5);

            return [
                'drug_id' => (int) $drugId,
                'drug' => $drug,
                'qty' => $qty,
                'avg_cost' => $qty > 0 ? round($value / $qty, 2) : 0,
                'stock_value' => round($value, 2),
                'selling_price' => $drug ? (float) $drug->price : 0,
                'min_stock' => $min,
                'status' => $qty <= 0 ? 'out' : ($qty < max($min, 1) ? 'low' : 'in_stock'),
                'batches_count' => $drugBatches->count(),
                'nearest_expiry' => $sellable->where('qty', '>', 0)->min('expiry_date')?->toDateString(),
            ];
        })->values();

        if ($status = $r->query('status')) {
            $rows = $rows->where('status', $status)->values();
        }
        if ($search = $r->query('q')) {
            $rows = $rows->filter(fn ($row) => str_contains((string) ($row['drug']?->name_ar ?? ''), $search)
                || str_contains((string) ($row['drug']?->name_en ?? ''), $search))->values();
        }

        $summary = [
            'total_products' => $rows->count(),
            'total_qty' => (int) $rows->sum('qty'),
            'stock_value_at_cost' => round((float) $rows->sum('stock_value'), 2),
            'low_stock_count' => $rows->where('status', 'low')->count(),
            'out_of_stock_count' => $rows->where('status', 'out')->count(),
            'near_expiry_30d_count' => $batches->where('qty', '>', 0)
                ->whereBetween('expiry_date', [today(), today()->addDays(30)])->count(),
            'expired_count' => $batches->where('qty', '>', 0)->where('expiry_date', '<', today())->count(),
        ];

        return ['summary' => $summary, 'products' => $rows];
    }

    public function batches(Request $r)
    {
        $q = StockBatch::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with(['drug:id,name_ar,name_en,price', 'supplier:id,name'])
            ->orderBy('expiry_date');
        if ($drugId = $r->query('drug_id')) {
            $q->where('drug_id', $drugId);
        }
        if ($r->query('expiring_in_days')) {
            $q->whereBetween('expiry_date', [today(), today()->addDays((int) $r->query('expiring_in_days'))]);
        }

        return $q->paginate(20);
    }

    public function batchShow(Request $r, StockBatch $batch)
    {
        if (! $r->user()->canAccessPharmacy((int) $batch->pharmacy_id)) {
            abort(403);
        }

        return $batch->load(['drug', 'supplier']);
    }

    public function movements(Request $r)
    {
        $q = StockMovement::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with(['drug:id,name_ar,name_en', 'user:id,name'])
            ->latest('id');
        if ($drugId = $r->query('drug_id')) {
            $q->where('drug_id', $drugId);
        }
        if ($type = $r->query('type')) {
            $q->where('type', $type);
        }

        return $q->paginate(20);
    }

    public function drugStock(Request $r, Drug $drug)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        $batches = StockBatch::withoutGlobalScopes()->where('drug_id', $drug->id)
            ->where('pharmacy_id', $pharmacyId)->with('supplier:id,name')->orderBy('expiry_date')->get();

        return [
            'drug' => $drug,
            'total_qty' => (int) $batches->where('expiry_date', '>=', today())->sum('qty'),
            'reserved_qty' => (int) $batches->sum('reserved_qty'),
            'stock_value' => round((float) $batches->sum(fn ($b) => $b->qty * (float) ($b->unit_cost ?? 0)), 2),
            'batches' => $batches,
        ];
    }

    public function receive(ReceiveStockRequest $request)
    {
        $user = $request->user();
        $pharmacyId = (int) $user->activePharmacyId();

        if (! $pharmacyId) {
            throw ValidationException::withMessages(['pharmacy' => 'المستخدم غير مرتبط بصيدلية.']);
        }

        return $this->stock->receive(
            $pharmacyId,
            (int) $request->input('drug_id'),
            $request->input('batch_no') ?: 'B'.now()->format('ymdHis'),
            $request->input('expiry_date'),
            (int) $request->input('qty'),
            [
                'unit_cost' => (float) ($request->input('unit_cost') ?? 0),
                'supplier_id' => $request->input('supplier_id'),
                'production_date' => $request->input('production_date'),
                'reason' => $request->input('reason'),
            ],
            (int) $user->id,
        );
    }

    public function adjust(AdjustStockRequest $request)
    {
        $user = $request->user();
        $pharmacyId = (int) $user->activePharmacyId();

        if (! $pharmacyId) {
            throw ValidationException::withMessages(['pharmacy' => 'المستخدم غير مرتبط بصيدلية.']);
        }

        $this->stock->adjust(
            $pharmacyId,
            (int) $request->input('drug_id'),
            (int) $request->input('batch_id'),
            (int) $request->input('qty_change'),
            $request->input('reason'),
            (int) $user->id,
        );

        return ['ok' => true];
    }

    public function fefo(Request $r, int $drugId)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        if (! $pharmacyId) {
            throw ValidationException::withMessages(['pharmacy' => 'المستخدم غير مرتبط بصيدلية.']);
        }

        return $this->fefo->getFirstBatch($pharmacyId, $drugId);
    }

    public function lowStock(Request $r)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        if (! $pharmacyId) {
            return collect();
        }

        return $this->stock->getLowStock($pharmacyId);
    }

    public function nearExpiry(Request $r)
    {
        $pharmacyId = (int) $r->user()->activePharmacyId();
        if (! $pharmacyId) {
            return collect();
        }

        return $this->stock->getNearExpiry($pharmacyId, (int) $r->query('days', 90));
    }
}
