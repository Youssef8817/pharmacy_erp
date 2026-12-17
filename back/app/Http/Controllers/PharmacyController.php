<?php

namespace App\Http\Controllers;

use App\Models\Pharmacy;
use App\Models\Sale;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class PharmacyController extends Controller
{
    public function index(Request $r)
    {
        $user = $r->user();
        $q = Pharmacy::withoutGlobalScopes()->whereIn('id', $user->accessiblePharmacyIds())
            ->withCount(['users', 'sales', 'stockBatches'])
            ->orderBy('id');

        if ($status = $r->query('status')) {
            $q->where('status', $status);
        }
        if ($search = $r->query('q')) {
            $q->where(fn ($w) => $w->where('name', 'like', "%$search%")
                ->orWhere('trade_name', 'like', "%$search%")
                ->orWhere('code', 'like', "%$search%"));
        }

        return $q->paginate(20);
    }

    public function store(Request $r)
    {
        if ($r->user()->role !== 'owner') {
            abort(403, 'إدارة الصيدليات للمالك فقط.');
        }

        $data = $r->validate([
            'name' => 'required|string|max:255',
            'trade_name' => 'nullable|string|max:255',
            'code' => 'nullable|string|max:50|unique:pharmacies,code',
            'phone' => 'nullable|string|max:50',
            'email' => 'nullable|email|max:255',
            'country' => 'nullable|string|max:100',
            'governorate' => 'nullable|string|max:100',
            'city' => 'nullable|string|max:100',
            'address' => 'nullable|string|max:500',
            'tax_id' => 'nullable|string|max:50',
            'license_no' => 'nullable|string|max:50',
            'currency' => 'nullable|string|max:10',
            'language' => 'nullable|string|max:10',
            'timezone' => 'nullable|string|max:50',
            'status' => ['nullable', Rule::in(['active', 'suspended'])],
            'settings' => 'nullable|array',
        ]);

        $pharmacy = Pharmacy::create(array_merge($data, [
            'owner_user_id' => $r->user()->id,
            'currency' => $data['currency'] ?? 'EGP',
            'language' => $data['language'] ?? 'ar',
            'timezone' => $data['timezone'] ?? 'Africa/Cairo',
            'status' => $data['status'] ?? 'active',
        ]));
        if (empty($pharmacy->code)) {
            $pharmacy->update(['code' => 'PH-'.str_pad((string) $pharmacy->id, 4, '0', STR_PAD_LEFT)]);
        }
        // Single operational location per pharmacy in MVP (no branch mgmt UI).
        $pharmacy->ensureDefaultBranch();

        return response()->json($pharmacy->loadCount(['users', 'sales', 'stockBatches']), 201);
    }

    public function show(Request $r, Pharmacy $pharmacy)
    {
        if (! $r->user()->canAccessPharmacy((int) $pharmacy->id)) {
            abort(403, 'لا تملك صلاحية الوصول لهذه الصيدلية.');
        }

        return $pharmacy->loadCount(['users', 'sales', 'stockBatches', 'expenses', 'shifts'])
            ->load(['users:id,pharmacy_id,name,email,role,status,phone,last_login_at']);
    }

    public function update(Request $r, Pharmacy $pharmacy)
    {
        if ($r->user()->role !== 'owner' || ! $r->user()->canAccessPharmacy((int) $pharmacy->id)) {
            abort(403, 'إدارة الصيدليات للمالك فقط.');
        }

        $data = $r->validate([
            'name' => 'sometimes|string|max:255',
            'trade_name' => 'nullable|string|max:255',
            'code' => ['nullable', 'string', 'max:50', Rule::unique('pharmacies', 'code')->ignore($pharmacy->id)],
            'phone' => 'nullable|string|max:50',
            'email' => 'nullable|email|max:255',
            'country' => 'nullable|string|max:100',
            'governorate' => 'nullable|string|max:100',
            'city' => 'nullable|string|max:100',
            'address' => 'nullable|string|max:500',
            'tax_id' => 'nullable|string|max:50',
            'license_no' => 'nullable|string|max:50',
            'currency' => 'sometimes|string|max:10',
            'language' => 'sometimes|string|max:10',
            'timezone' => 'sometimes|string|max:50',
            'status' => ['sometimes', Rule::in(['active', 'suspended'])],
            'settings' => 'nullable|array',
        ]);

        if (isset($data['settings']) && is_array($data['settings'])) {
            $data['settings'] = array_merge($pharmacy->settings ?? [], $data['settings']);
        }

        $pharmacy->update($data);

        return $pharmacy->fresh()->loadCount(['users', 'sales', 'stockBatches']);
    }

    public function destroy(Request $r, Pharmacy $pharmacy)
    {
        if ($r->user()->role !== 'owner' || ! $r->user()->canAccessPharmacy((int) $pharmacy->id)) {
            abort(403, 'إدارة الصيدليات للمالك فقط.');
        }

        if (Sale::withoutGlobalScopes()->where('pharmacy_id', $pharmacy->id)->exists()) {
            return response()->json(['message' => 'لا يمكن حذف صيدلية لها حركات. عطّلها بدلاً من حذفها.'], 422);
        }

        $pharmacy->delete();

        return response()->noContent();
    }
}
