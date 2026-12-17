<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreDrugRequest;
use App\Models\Drug;
use App\Models\StockBatch;
use App\Models\StockMovement;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\StreamedResponse;

class DrugController extends Controller
{
    private function visibleQuery(Request $r)
    {
        $accessible = $r->user()->accessiblePharmacyIds();

        return Drug::withoutGlobalScopes()
            ->where(fn ($q) => $q->whereNull('pharmacy_id')->orWhereIn('pharmacy_id', $accessible))
            ->where('deleted', false);
    }

    private function withStock(Request $r, $drugs)
    {
        $pharmacyId = $r->user()->activePharmacyId();
        $branchId = $r->user()->activeBranchId();
        $ids = collect($drugs->items() ?? $drugs)->pluck('id');
        $qtys = StockBatch::withoutGlobalScopes()->whereIn('drug_id', $ids)
            ->when($pharmacyId, fn ($q) => $q->where('pharmacy_id', $pharmacyId))
            ->when($branchId, fn ($q) => $q->where(fn ($w) => $w->where('branch_id', $branchId)->orWhereNull('branch_id')))
            ->where('expiry_date', '>=', today())
            ->selectRaw('drug_id, SUM(qty) as total')->groupBy('drug_id')->pluck('total', 'drug_id');

        foreach (($drugs->items() ?? $drugs) as $drug) {
            $drug->available_qty = (int) ($qtys[$drug->id] ?? 0);
            $drug->is_low_stock = $drug->available_qty > 0 && $drug->available_qty < max((int) ($drug->min_stock ?? 5), 1);
        }

        return $drugs;
    }

    public function index(Request $r)
    {
        $q = $this->visibleQuery($r);
        if ($s = $r->query('q')) {
            $q->where(fn ($w) => $w->where('name_ar', 'like', "%$s%")
                ->orWhere('name_en', 'like', "%$s%")
                ->orWhere('active_ingredient', 'like', "%$s%")
                ->orWhereJsonContains('barcodes', $s));
        }
        if ($category = $r->query('category')) {
            $q->where('category', $category);
        }
        if ($r->query('is_local') !== null) {
            $q->where('is_local', $r->boolean('is_local'));
        }
        if ($r->query('is_active') !== null) {
            $q->where('is_active', $r->boolean('is_active'));
        }

        return $this->withStock($r, $q->orderBy('name_ar')->paginate(20));
    }

    /** Unified central catalog the pharmacy can copy from (never auto-published). */
    public function centralCatalog(Request $r)
    {
        $q = Drug::withoutGlobalScopes()->whereNull('pharmacy_id')->where('deleted', false);
        if ($s = $r->query('q')) {
            $q->where(fn ($w) => $w->where('name_ar', 'like', "%$s%")
                ->orWhere('name_en', 'like', "%$s%")
                ->orWhereJsonContains('barcodes', $s));
        }

        return $q->orderBy('name_ar')->paginate(20);
    }

    public function store(StoreDrugRequest $request)
    {
        $data = $request->validated();
        $isLocal = (bool) ($data['is_local'] ?? false) || ! empty($data['pharmacy_id']);

        if ($isLocal) {
            $pharmacyId = (int) ($data['pharmacy_id'] ?? $request->user()->activePharmacyId());
            if (! $request->user()->canAccessPharmacy($pharmacyId)) {
                abort(403);
            }
            $data['pharmacy_id'] = $pharmacyId;
            $data['is_local'] = true;
        } else {
            $data['pharmacy_id'] = null;
            $data['is_local'] = false;
        }

        return response()->json(Drug::create($data), 201);
    }

    public function show(Request $r, Drug $drug)
    {
        if ($drug->pharmacy_id && ! $r->user()->canAccessPharmacy((int) $drug->pharmacy_id)) {
            abort(403);
        }
        $pharmacyId = $r->user()->activePharmacyId();
        $batches = StockBatch::withoutGlobalScopes()->where('drug_id', $drug->id)
            ->when($pharmacyId, fn ($q) => $q->where('pharmacy_id', $pharmacyId))
            ->orderBy('expiry_date')->get();
        $movements = StockMovement::withoutGlobalScopes()->where('drug_id', $drug->id)
            ->when($pharmacyId, fn ($q) => $q->where('pharmacy_id', $pharmacyId))
            ->latest()->limit(20)->get();

        return [
            'drug' => $drug,
            'total_qty' => (int) $batches->where('expiry_date', '>=', today())->sum('qty'),
            'stock_value_at_cost' => round((float) $batches->sum(fn ($b) => $b->qty * (float) ($b->unit_cost ?? 0)), 2),
            'batches' => $batches,
            'recent_movements' => $movements,
        ];
    }

    public function update(Request $r, Drug $drug)
    {
        if ($drug->pharmacy_id && ! $r->user()->canAccessPharmacy((int) $drug->pharmacy_id)) {
            abort(403);
        }
        $data = $r->validate([
            'name_ar' => 'sometimes|string|max:255',
            'name_en' => 'nullable|string|max:255',
            'active_ingredient' => 'nullable|string|max:255',
            'form' => 'nullable|string|max:100',
            'strength' => 'nullable|string|max:100',
            'category' => 'nullable|string|max:100',
            'manufacturer' => 'nullable|string|max:255',
            'unit' => 'nullable|string|max:50',
            'sell_by_unit' => 'nullable|boolean',
            'min_stock' => 'nullable|integer|min:0',
            'image_url' => 'nullable|string|max:500',
            'is_active' => 'nullable|boolean',
            'price' => 'sometimes|numeric|min:0',
            'barcodes' => 'nullable|array',
            'barcodes.*' => 'string|max:50',
        ]);

        $drug->update($data);

        return $drug->fresh();
    }

    public function destroy(Drug $drug)
    {
        $drug->update(['deleted' => true, 'is_active' => false]);

        return response()->json(['ok' => true]);
    }

    public function import(Request $r)
    {
        $r->validate(['file' => 'required|file', 'is_local' => 'nullable|boolean']);
        $rows = array_map('str_getcsv', file($r->file('file')->getRealPath()));
        $header = array_shift($rows);
        $errors = [];
        $count = 0;
        $pharmacyId = $r->boolean('is_local') ? (int) $r->user()->activePharmacyId() : null;

        foreach ($rows as $i => $row) {
            if (count($row) !== count($header)) {
                $errors[] = ['row' => $i + 2, 'error' => 'عدد الأعمدة غير مطابق'];

                continue;
            }
            $data = array_combine($header, $row);
            try {
                Drug::create([
                    'pharmacy_id' => $pharmacyId,
                    'is_local' => $pharmacyId !== null,
                    'name_ar' => $data['name_ar'],
                    'name_en' => $data['name_en'] ?? null,
                    'active_ingredient' => $data['active_ingredient'] ?? null,
                    'form' => $data['form'] ?? null,
                    'strength' => $data['strength'] ?? null,
                    'category' => $data['category'] ?? null,
                    'manufacturer' => $data['manufacturer'] ?? null,
                    'min_stock' => isset($data['min_stock']) ? (int) $data['min_stock'] : 5,
                    'price' => $data['price'] ?? 0,
                    'barcodes' => isset($data['barcodes']) && $data['barcodes'] !== '' ? explode(';', $data['barcodes']) : null,
                ]);
                $count++;
            } catch (\Throwable $e) {
                $errors[] = ['row' => $i + 2, 'error' => $e->getMessage()];
            }
        }

        return response()->json(['imported' => $count, 'errors' => $errors]);
    }

    public function export(Request $r): StreamedResponse
    {
        $drugs = $this->visibleQuery($r)->orderBy('name_ar')->get();

        return response()->streamDownload(function () use ($drugs) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, ['الاسم العربي', 'الاسم الإنجليزي', 'المادة الفعالة', 'التركيز', 'الشكل', 'التصنيف', 'سعر البيع', 'الباركود', 'محلي؟']);
            foreach ($drugs as $d) {
                fputcsv($out, [$d->name_ar, $d->name_en, $d->active_ingredient, $d->strength, $d->form, $d->category, $d->price, implode(';', $d->barcodes ?? []), $d->is_local ? 'نعم' : 'لا']);
            }
            fclose($out);
        }, 'products.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
