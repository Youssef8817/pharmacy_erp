<?php

namespace App\Http\Controllers;

use App\Models\AvailabilityState;
use App\Models\Pharmacy;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class PharmaFinderController extends Controller
{
    public function searchInsights(Request $request)
    {
        $request->validate([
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
        ]);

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

        return [
            'pharmacy' => $pharmacy,
            'owner' => $owner,
        ];
    }
}
