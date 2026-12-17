<?php

namespace App\Http\Controllers;

use App\Models\PharmacyBranch;
use Illuminate\Http\Request;

class BranchController extends Controller
{
    public function index(Request $request)
    {
        $pharmacyId = $request->user('sanctum')->pharmacy_id;

        return PharmacyBranch::where('pharmacy_id', $pharmacyId)->get();
    }

    public function store(Request $request)
    {
        $user = $request->user('sanctum');

        if (! $user->hasRole(['owner'])) {
            abort(403, 'Only pharmacy owners can create branches');
        }

        $request->validate([
            'name' => 'required|string|max:255',
            'address' => 'nullable|string',
            'lat' => 'nullable|numeric|between:-90,90',
            'lng' => 'nullable|numeric|between:-180,180',
            'phone' => 'nullable|string|max:50',
            'is_24h' => 'boolean',
            'working_hours' => 'nullable|array',
            'is_published' => 'boolean',
        ]);

        $branch = PharmacyBranch::create([
            'pharmacy_id' => $user->pharmacy_id,
            'name' => $request->name,
            'address' => $request->address,
            'lat' => $request->lat,
            'lng' => $request->lng,
            'phone' => $request->phone,
            'is_24h' => $request->boolean('is_24h'),
            'working_hours' => $request->working_hours,
            'is_published' => $request->boolean('is_published', false),
        ]);

        return $branch;
    }

    public function show(Request $request, PharmacyBranch $branch)
    {
        $user = $request->user('sanctum');
        if ($branch->pharmacy_id !== $user->pharmacy_id) {
            abort(403);
        }

        return $branch;
    }

    public function update(Request $request, PharmacyBranch $branch)
    {
        $user = $request->user('sanctum');
        if ($branch->pharmacy_id !== $user->pharmacy_id) {
            abort(403);
        }

        if (! $user->hasRole(['owner'])) {
            abort(403, 'Only pharmacy owners can update branches');
        }

        $request->validate([
            'name' => 'sometimes|string|max:255',
            'address' => 'nullable|string',
            'lat' => 'nullable|numeric|between:-90,90',
            'lng' => 'nullable|numeric|between:-180,180',
            'phone' => 'nullable|string|max:50',
            'is_24h' => 'boolean',
            'working_hours' => 'nullable|array',
            'is_published' => 'boolean',
        ]);

        $branch->update($request->only(['name', 'address', 'lat', 'lng', 'phone', 'is_24h', 'working_hours', 'is_published']));

        return $branch;
    }

    public function destroy(Request $request, PharmacyBranch $branch)
    {
        $user = $request->user('sanctum');
        if ($branch->pharmacy_id !== $user->pharmacy_id) {
            abort(403);
        }

        if (! $user->hasRole(['owner'])) {
            abort(403, 'Only pharmacy owners can delete branches');
        }

        $branch->delete();

        return response()->noContent();
    }

    public function generateApiKey(Request $request, PharmacyBranch $branch)
    {
        $user = $request->user('sanctum');
        if ($branch->pharmacy_id !== $user->pharmacy_id) {
            abort(403);
        }

        if (! $user->hasRole(['owner'])) {
            abort(403, 'Only pharmacy owners can generate API keys');
        }

        $apiKey = $branch->generateApiKey();

        return ['api_key' => $apiKey];
    }
}
