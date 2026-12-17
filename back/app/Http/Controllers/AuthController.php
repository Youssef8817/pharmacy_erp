<?php

namespace App\Http\Controllers;

use App\Models\ActivityLog;
use App\Models\Pharmacy;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    private function payload(User $u, bool $withToken = false): array
    {
        $data = $u->toArray();
        $data['pharmacy'] = $u->pharmacy;
        $data['accessible_pharmacies'] = $u->accessiblePharmacies();
        $data['permissions'] = $u->resolvedPermissions();
        $data['active_pharmacy_id'] = $u->activePharmacyId();
        $data['active_branch_id'] = $u->activeBranchId();

        $payload = ['user' => $data];
        if ($withToken) {
            $payload['token'] = $u->createToken('api')->plainTextToken;
        }

        return $payload;
    }

    public function register(Request $r)
    {
        $r->validate(['pharmacy_name' => 'required', 'name' => 'required', 'email' => 'required|email|unique:users', 'password' => 'required|min:6']);
        $p = Pharmacy::create(['name' => $r->pharmacy_name]);
        $u = User::create(['name' => $r->name, 'email' => $r->email, 'password' => Hash::make($r->password), 'role' => 'owner', 'pharmacy_id' => $p->id]);
        $p->update(['owner_user_id' => $u->id, 'code' => 'PH-'.str_pad((string) $p->id, 4, '0', STR_PAD_LEFT)]);
        $p->ensureDefaultBranch();

        return response()->json($this->payload($u, true));
    }

    public function login(Request $r)
    {
        $r->validate(['email' => 'required|email', 'password' => 'required']);
        $u = User::where('email', $r->email)->first();
        if (! $u || ! Hash::check($r->password, $u->password)) {
            return response()->json(['message' => 'Invalid credentials'], 401);
        }
        if ($u->isSuspended()) {
            return response()->json(['message' => 'الحساب موقوف. تواصل مع مالك الصيدلية.'], 403);
        }
        $u->update(['last_login_at' => now()]);

        return response()->json($this->payload($u, true));
    }

    public function logout(Request $r)
    {
        $r->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'logged out']);
    }

    public function me(Request $r)
    {
        // Flat user shape (legacy contract) enriched with workspace fields.
        return response()->json($this->payload($r->user())['user']);
    }

    public function refresh(Request $r)
    {
        $token = $r->user()->createToken('api')->plainTextToken;
        $r->user()->currentAccessToken()->delete();

        return response()->json(['token' => $token]);
    }
}