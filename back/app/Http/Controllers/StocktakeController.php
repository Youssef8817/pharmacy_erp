<?php

namespace App\Http\Controllers;

use App\Models\Stocktake;
use App\Services\StocktakeService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class StocktakeController extends Controller
{
    public function __construct(protected StocktakeService $stocktakes) {}

    public function index(Request $r)
    {
        return Stocktake::withoutGlobalScopes()->where('pharmacy_id', $r->user()->activePharmacyId())
            ->with('user:id,name')
            ->withCount('items')
            ->latest()->paginate(20);
    }

    public function store(Request $r)
    {
        $data = $r->validate([
            'type' => 'nullable|in:full,partial',
            'drug_ids' => 'nullable|array',
            'drug_ids.*' => 'exists:drugs,id',
            'notes' => 'nullable|string|max:500',
        ]);

        $user = $r->user();
        $stocktake = $this->stocktakes->create(
            (int) $user->activePharmacyId(),
            $user->resolveBranchIdForWrite(),
            (int) $user->id,
            $data['type'] ?? 'full',
            $data['drug_ids'] ?? null,
            $data['notes'] ?? null,
        );

        return response()->json($stocktake, 201);
    }

    public function show(Request $r, Stocktake $stocktake)
    {
        return $stocktake->load(['items.drug', 'items.batch', 'user', 'approver']);
    }

    public function record(Request $r, Stocktake $stocktake)
    {
        $data = $r->validate([
            'items' => 'required|array',
            'items.*.stocktake_item_id' => 'required|exists:stocktake_items,id',
            'items.*.actual_qty' => 'required|integer|min:0',
            'items.*.reason' => 'nullable|string|max:500',
        ]);

        return $this->stocktakes->recordCounts((int) $stocktake->id, $data['items']);
    }

    public function approve(Request $r, Stocktake $stocktake)
    {
        // Approving a stocktake changes stock: owner/pharmacist only, and
        // cashiers need the explicit stocktaking permission override.
        if ($r->user()->role === 'cashier' && ! $r->user()->hasPermission('stocktaking')) {
            throw ValidationException::withMessages(['permission' => 'ليست لديك صلاحية اعتماد الجرد.']);
        }

        return $this->stocktakes->approve((int) $stocktake->id, (int) $r->user()->id);
    }

    public function cancel(Request $r, Stocktake $stocktake)
    {
        return $this->stocktakes->cancel((int) $stocktake->id);
    }
}
