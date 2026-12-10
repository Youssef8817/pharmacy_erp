<?php

namespace App\Http\Controllers;

use App\Models\AvailabilityState;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class PharmaFinderController extends Controller
{
    public function syncStatus(Request $request, $id)
    {
        $branch = PharmacyBranch::findOrFail($id);

        // Verify the API key for external access
        $apiKey = $request->header('X-API-Key');
        if ($apiKey && $branch->verifyApiKey($apiKey)) {
            // External Team 2 app access
            return $this->getSyncStatusData($branch);
        }

        // Internal authenticated access
        $user = $request->user();
        if ($user && $branch->pharmacy_id === $user->pharmacy_id) {
            return $this->getSyncStatusData($branch);
        }

        abort(403);
    }

    private function getSyncStatusData(PharmacyBranch $branch)
    {
        $lastSynced = $branch->last_synced_at?->toISOString();
        $pendingChanges = AvailabilityState::where('branch_id', $branch->id)
            ->where('updated_at', '>', $branch->last_synced_at ?? '1970-01-01')
            ->count();

        return [
            'branch_id' => $branch->id,
            'branch_name' => $branch->name,
            'last_synced_at' => $lastSynced,
            'pending_changes' => $pendingChanges,
            'is_synced' => $pendingChanges === 0,
        ];
    }

    public function searchInsights(Request $request)
    {
        $request->validate([
            'branch_id' => 'nullable|exists:pharmacy_branches,id',
            'days' => 'nullable|integer|min:1|max:365',
        ]);

        $days = $request->integer('days', 30);
        $since = now()->subDays($days);

        $query = DB::table('search_logs')
            ->where('created_at', '>=', $since)
            ->select('query')
            ->selectRaw('COUNT(*) as search_count')
            ->selectRaw('SUM(CASE WHEN results_count > 0 THEN 1 ELSE 0 END) as successful_searches')
            ->groupBy('query')
            ->orderByDesc('search_count');

        if ($request->branch_id) {
            $query->where('branch_id', $request->branch_id);
        }

        $insights = $query->limit(100)->get()->map(function ($row) {
            return [
                'query' => $row->query,
                'search_count' => (int) $row->search_count,
                'successful_searches' => (int) $row->successful_searches,
                'success_rate' => $row->search_count > 0
                    ? round(($row->successful_searches / $row->search_count) * 100, 2)
                    : 0,
            ];
        });

        return [
            'period_days' => $days,
            'insights' => $insights,
        ];
    }

    public function onboard(Request $request)
    {
        $request->validate([
            'pharmacy_name' => 'required|string|max:255',
            'pharmacy_email' => 'required|email|unique:pharmacies,email',
            'pharmacy_phone' => 'nullable|string|max:50',
            'pharmacy_address' => 'nullable|string',
            'owner_name' => 'required|string|max:255',
            'owner_email' => 'required|email|unique:users,email',
            'owner_password' => 'required|string|min:8|confirmed',
            'branch_name' => 'required|string|max:255',
            'branch_address' => 'nullable|string',
            'branch_lat' => 'nullable|numeric|between:-90,90',
            'branch_lng' => 'nullable|numeric|between:-180,180',
            'branch_phone' => 'nullable|string|max:50',
            'branch_is_24h' => 'boolean',
            'branch_working_hours' => 'nullable|array',
        ]);

        DB::transaction(function () use ($request) {
            $pharmacy = Pharmacy::create([
                'name' => $request->pharmacy_name,
                'email' => $request->pharmacy_email,
                'phone' => $request->pharmacy_phone,
                'address' => $request->pharmacy_address,
                'is_published' => false,
            ]);

            $owner = User::create([
                'name' => $request->owner_name,
                'email' => $request->owner_email,
                'password' => Hash::make($request->owner_password),
                'pharmacy_id' => $pharmacy->id,
                'role' => 'owner',
            ]);

            $branch = PharmacyBranch::create([
                'pharmacy_id' => $pharmacy->id,
                'name' => $request->branch_name,
                'address' => $request->branch_address,
                'lat' => $request->branch_lat,
                'lng' => $request->branch_lng,
                'phone' => $request->branch_phone,
                'is_24h' => $request->boolean('branch_is_24h', false),
                'working_hours' => $request->branch_working_hours,
                'is_published' => false,
            ]);

            $owner->branch_id = $branch->id;
            $owner->save();

            $apiKey = $branch->generateApiKey();

            return [
                'pharmacy' => $pharmacy,
                'owner' => $owner,
                'branch' => $branch,
                'api_key' => $apiKey,
            ];
        });
    }
}
