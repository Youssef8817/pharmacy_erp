<?php

namespace App\Http\Controllers;

use App\Models\Pharmacy;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class UserAdminController extends Controller
{
    public function index(Request $r)
    {
        if ($r->user()->role !== 'owner') {
            abort(403, 'إدارة المستخدمين للمالك فقط.');
        }

        return User::withoutGlobalScopes()
            ->whereIn('pharmacy_id', $r->user()->accessiblePharmacyIds())
            ->with('pharmacy:id,name')
            ->orderBy('id')
            ->paginate(20);
    }

    public function store(Request $r)
    {
        if ($r->user()->role !== 'owner') {
            abort(403, 'إدارة المستخدمين للمالك فقط.');
        }

        $data = $r->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'nullable|string|max:50',
            'password' => 'required|string|min:6',
            'pharmacy_id' => 'required|exists:pharmacies,id',
            'role' => ['required', Rule::in(['pharmacist', 'cashier', 'owner'])],
            'permissions' => 'nullable|array',
        ]);

        if (! $r->user()->canAccessPharmacy((int) $data['pharmacy_id'])) {
            abort(403, 'لا تملك هذه الصيدلية.');
        }

        $pharmacy = Pharmacy::findOrFail($data['pharmacy_id']);
        $branch = $pharmacy->ensureDefaultBranch();

        $user = User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'phone' => $data['phone'] ?? null,
            'password' => Hash::make($data['password']),
            'pharmacy_id' => $data['pharmacy_id'],
            'branch_id' => $branch->id,
            'role' => $data['role'],
            'status' => 'active',
            'permissions' => $data['permissions'] ?? null,
        ]);

        return response()->json($user->load('pharmacy'), 201);
    }

    public function update(Request $r, User $user)
    {
        if ($r->user()->role !== 'owner') {
            abort(403, 'إدارة المستخدمين للمالك فقط.');
        }
        if (! $r->user()->canAccessPharmacy((int) $user->pharmacy_id)) {
            abort(403);
        }

        $data = $r->validate([
            'name' => 'sometimes|string|max:255',
            'email' => ['sometimes', 'email', Rule::unique('users', 'email')->ignore($user->id)],
            'phone' => 'nullable|string|max:50',
            'password' => 'nullable|string|min:6',
            'pharmacy_id' => 'sometimes|exists:pharmacies,id',
            'role' => ['sometimes', Rule::in(['pharmacist', 'cashier', 'owner'])],
            'status' => ['sometimes', Rule::in(['active', 'suspended'])],
            'permissions' => 'nullable|array',
        ]);

        if (isset($data['pharmacy_id']) && ! $r->user()->canAccessPharmacy((int) $data['pharmacy_id'])) {
            abort(403, 'لا تملك الصيدلية الهدف.');
        }
        if (($data['status'] ?? null) === 'suspended' && (int) $user->id === (int) $r->user()->id) {
            return response()->json(['message' => 'لا يمكنك إيقاف حسابك الحالي.'], 422);
        }

        if (! empty($data['password'])) {
            $data['password'] = Hash::make($data['password']);
        } else {
            unset($data['password']);
        }

        $user->update($data);

        return $user->fresh()->load('pharmacy');
    }

    public function destroy(Request $r, User $user)
    {
        // Suspend instead of delete: history (sales/shifts) must stay attributable.
        if ($r->user()->role !== 'owner') {
            abort(403, 'إدارة المستخدمين للمالك فقط.');
        }
        if (! $r->user()->canAccessPharmacy((int) $user->pharmacy_id)) {
            abort(403);
        }
        if ((int) $user->id === (int) $r->user()->id) {
            return response()->json(['message' => 'لا يمكنك إيقاف حسابك الحالي.'], 422);
        }
        $user->update(['status' => 'suspended']);
        $user->tokens()->delete();

        return $user->fresh();
    }
}
