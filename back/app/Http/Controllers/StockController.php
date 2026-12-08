<?php
namespace App\Http\Controllers;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\AvailabilityState;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class StockController extends Controller {
    public function receive(Request $r) {
        $r->validate(['drug_id'=>'required','batch_no'=>'required','expiry_date'=>'required|date|after:today','qty'=>'required|integer|min:1']);
        return DB::transaction(function() use ($r) {
            $b = StockBatch::create(['pharmacy_id'=>auth()->user()->pharmacy_id,'drug_id'=>$r->drug_id,'batch_no'=>$r->batch_no,'expiry_date'=>$r->expiry_date,'qty'=>$r->qty]);
            StockMovement::create(['pharmacy_id'=>auth()->user()->pharmacy_id,'drug_id'=>$r->drug_id,'stock_batch_id'=>$b->id,'type'=>'receive','qty_change'=>$r->qty,'ref'=>'manual']);
            $this->updateAvailability($r->drug_id);
            return $b;
        });
    }
    public function adjust(Request $r) {
        $r->validate(['drug_id'=>'required','qty_change'=>'required|integer','reason'=>'required']);
        return DB::transaction(function() use ($r) {
            $ph = auth()->user()->pharmacy_id;
            $batch = StockBatch::where('pharmacy_id',$ph)->where('drug_id',$r->drug_id)->where('qty','>',0)->where('expiry_date','>=',now()->toDateString())->orderBy('expiry_date')->first();
            if ($batch) { $batch->qty += $r->qty_change; if ($batch->qty<0) $batch->qty=0; $batch->save(); }
            StockMovement::create(['pharmacy_id'=>$ph,'drug_id'=>$r->drug_id,'stock_batch_id'=>$batch?->id,'type'=>'adjustment','qty_change'=>$r->qty_change,'ref'=>$r->reason]);
            $this->updateAvailability($r->drug_id);
            return ['ok'=>true];
        });
    }
    public function fefo($drugId) {
        return StockBatch::where('pharmacy_id',auth()->user()->pharmacy_id)->where('drug_id',$drugId)->where('qty','>',0)->where('expiry_date','>=',now()->toDateString())->orderBy('expiry_date')->first();
    }
    public function lowStock() {
        $ph = auth()->user()->pharmacy_id;
        return StockBatch::where('pharmacy_id',$ph)->select('drug_id')->selectRaw('SUM(qty) as total')->groupBy('drug_id')->having('total','<',5)->get();
    }
    public function nearExpiry() {
        $ph = auth()->user()->pharmacy_id;
        return StockBatch::where('pharmacy_id',$ph)->where('expiry_date','<=',now()->addDays(90)->toDateString())->where('qty','>',0)->orderBy('expiry_date')->get();
    }
    private function updateAvailability($drugId) {
        $ph = auth()->user()->pharmacy_id;
        $total = StockBatch::where('pharmacy_id',$ph)->where('drug_id',$drugId)->where('expiry_date','>=',now()->toDateString())->sum('qty');
        $status = $total<=0?'out':($total<5?'low':'in_stock');
        $price = optional(\App\Models\Drug::find($drugId))->price ?? 0;
        AvailabilityState::updateOrCreate(['pharmacy_id'=>$ph,'drug_id'=>$drugId],['status'=>$status,'price'=>$price]);
    }
}
