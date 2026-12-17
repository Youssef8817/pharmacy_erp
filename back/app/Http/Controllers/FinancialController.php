<?php

namespace App\Http\Controllers;

use App\Models\ActivityLog;
use App\Services\FinancialService;
use App\Support\Period;
use Illuminate\Http\Request;

class FinancialController extends Controller
{
    public function __construct(protected FinancialService $financials) {}

    public function summary(Request $r)
    {
        [$from, $to] = Period::resolve($r);

        return $this->financials->summary((int) $r->user()->activePharmacyId(), $from, $to);
    }

    public function statement(Request $r)
    {
        [$from, $to] = Period::resolve($r);
        $movements = $this->financials->cashStatement((int) $r->user()->activePharmacyId(), $from, $to);
        if ($type = $r->query('type')) {
            $movements = $movements->where('type', $type);
        }

        return $movements->values();
    }

    public function profit(Request $r)
    {
        [$from, $to] = Period::resolve($r);
        $s = $this->financials->summary((int) $r->user()->activePharmacyId(), $from, $to);

        return [
            'total_sales' => $s['total_sales'],
            'cogs' => $s['cogs'],
            'gross_profit' => $s['gross_profit'],
            'gross_margin_percent' => $s['gross_margin_percent'],
            'expenses' => $s['expenses'],
            'operating_result_estimate' => $s['operating_result_estimate'],
            'note' => $s['note'],
        ];
    }
}
