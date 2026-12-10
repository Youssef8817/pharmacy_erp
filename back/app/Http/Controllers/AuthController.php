<?php

namespace App\Http\Controllers;

use App\Models\Pharmacy;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(Request $r)
    {
        $r->validate(['pharmacy_name' => 'required', 'name' => 'required', 'email' => 'required|email|unique:users', 'password' => 'required|min:6']);
        $p = Pharmacy::create(['name' => $r->pharmacy_name]);
        $u = User::create(['name' => $r->name, 'email' => $r->email, 'password' => Hash::make($r->password), 'role' => 'owner', 'pharmacy_id' => $p->id]);

        return response()->json(['token' => $u->createToken('api')->plainTextToken, 'user' => $u]);
    }

    public function login(Request $r)
    {
        $r->validate(['email' => 'required|email', 'password' => 'required']);
        $u = User::where('email', $r->email)->first();
        if (! $u || ! Hash::check($r->password, $u->password)) {
            return response()->json(['message' => 'Invalid credentials'], 401);
        }

        return response()->json(['token' => $u->createToken('api')->plainTextToken, 'user' => $u]);
    }

    public function logout(Request $r)
    {
        $r->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'logged out']);
    }

    public function me(Request $r)
    {
        return $r->user()->load('pharmacy');
    }

    public function refresh(Request $r)
    {
        $token = $r->user()->createToken('api')->plainTextToken;
        $r->user()->currentAccessToken()->delete();

        return response()->json(['token' => $token]);
    }
}
