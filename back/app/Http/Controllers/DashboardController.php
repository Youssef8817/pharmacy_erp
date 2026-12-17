<?php

namespace App\Http\Controllers;

use App\Services\DashboardService;
use App\Support\Period;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function __construct(protected DashboardService $dashboard) {}

    public function index(Request $r)
    {
        $pharmacyId = $r->user()->activePharmacyId();
        if (! $pharmacyId) {
            abort(422, 'لا توجد صيدلية نشطة.');
        }
        [$from, $to] = Period::resolve($r);

        return $this->dashboard->forPharmacy((int) $pharmacyId, $from, $to);
    }

    public function ownerWorkspace(Request $r)
    {
        if ($r->user()->role !== 'owner') {
            abort(403, 'مساحة المالك للمالك فقط.');
        }
        [$from, $to] = Period::resolve($r);

        return $this->dashboard->ownerWorkspace($r->user()->accessiblePharmacyIds(), $from, $to);
    }
}
