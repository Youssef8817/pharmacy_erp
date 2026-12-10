<?php

namespace App\Http\Controllers;

use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\StockBatch;
use App\Models\StockMovement;

class ReportController extends Controller
{
    public function salesToday()
    {
        $ph = auth()->user()->pharmacy_id;

        return Sale::where('pharmacy_id', $ph)->whereDate('created_at', today())->get();
    }

    public function salesMonth()
    {
        $ph = auth()->user()->pharmacy_id;

        return Sale::where('pharmacy_id', $ph)->whereMonth('created_at', now()->month)->get();
    }

    public function lowStock()
    {
        $ph = auth()->user()->pharmacy_id;

        return StockBatch::where('pharmacy_id', $ph)->select('drug_id')->selectRaw('SUM(qty) as total')->groupBy('drug_id')->having('total', '<', 5)->get();
    }

    public function nearExpiry()
    {
        $ph = auth()->user()->pharmacy_id;

        return StockBatch::where('pharmacy_id', $ph)->where('expiry_date', '<=', now()->addDays(90))->where('qty', '>', 0)->orderBy('expiry_date')->get();
    }

    public function topSelling()
    {
        $ph = auth()->user()->pharmacy_id;

        return SaleItem::whereHas('sale', fn ($q) => $q->where('pharmacy_id', $ph))->select('drug_id')->selectRaw('SUM(qty) as total')->groupBy('drug_id')->orderByDesc('total')->limit(10)->get();
    }

    public function itemMovement($drugId)
    {
        $ph = auth()->user()->pharmacy_id;

        return StockMovement::where('pharmacy_id', $ph)->where('drug_id', $drugId)->orderByDesc('created_at')->get();
    }
}
