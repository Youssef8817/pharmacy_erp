<?php
namespace App\Http\Controllers;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\AvailabilityState;
use App\Models\Drug;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class SaleController extends Controller {
    public function store(Request $r) {
        $r->validate(['items'=>'required|array','discount'=>'nullable|numeric|min:0']);
        $ph = auth()->user()->pharmacy_id;
        // validate discount <= total later; ensure non-negative
        return DB::transaction(function() use ($r,$ph) {
            $sale = Sale::create(['pharmacy_id'=>$ph,'total'=>0,'discount'=>$r->discount??0]);
            $total = 0;
            foreach ($r->items as $it) {
                $qty = $it['qty']; $drugId = $it['drug_id'];
                // FEFO
                $batches = StockBatch::where('pharmacy_id',$ph)->where('drug_id',$drugId)->where('qty','>',0)->where('expiry_date','>=',now()->toDateString())->orderBy('expiry_date')->lockForUpdate()->get();
                $remaining = $qty;
                foreach ($batches as $b) {
                    if ($remaining<=0) break;
                    $take = min($b->qty,$remaining);
                    $b->qty -= $take; $b->save();
                    SaleItem::create(['sale_id'=>$sale->id,'drug_id'=>$drugId,'stock_batch_id'=>$b->id,'qty'=>$take,'unit_price'=>Drug::find($drugId)->price]);
                    StockMovement::create(['pharmacy_id'=>$ph,'drug_id'=>$drugId,'stock_batch_id'=>$b->id,'type'=>'sale','qty_change'=>-$take,'ref'=>'sale '.$sale->id]);
                    $remaining -= $take;
                }
                if ($remaining>0) abort(422,'Insufficient stock');
                $total += (Drug::find($drugId)->price)*$qty;
            }
            $discount = $r->discount??0;
            $sale->update(['total'=>max(0,$total-$discount)]);
            // availability update unique drugs
            foreach (collect($r->items)->pluck('drug_id')->unique() as $did) {
                $tot = StockBatch::where('pharmacy_id',$ph)->where('drug_id',$did)->where('expiry_date','>=',now()->toDateString())->sum('qty');
                $status = $tot<=0?'out':($tot<5?'low':'in_stock');
                AvailabilityState::updateOrCreate(['pharmacy_id'=>$ph,'drug_id'=>$did],['status'=>$status,'price'=>Drug::find($did)->price]);
            }
            return $sale->load('items');
        });
    }
    public function returnSale($id) {
        $ph = auth()->user()->pharmacy_id;
        $sale = Sale::where('pharmacy_id',$ph)->findOrFail($id);
        return DB::transaction(function() use ($sale,$ph) {
            $drugIds = [];
            foreach ($sale->items as $si) {
                $b = StockBatch::find($si->stock_batch_id);
                if ($b) { $b->qty += $si->qty; $b->save(); }
                StockMovement::create(['pharmacy_id'=>$sale->pharmacy_id,'drug_id'=>$si->drug_id,'stock_batch_id'=>$si->stock_batch_id,'type'=>'return','qty_change'=>$si->qty,'ref'=>'return sale '.$sale->id]);
                $drugIds[] = $si->drug_id;
            }
            foreach (array_unique($drugIds) as $did) {
                $tot = StockBatch::where('pharmacy_id',$ph)->where('drug_id',$did)->where('expiry_date','>=',now()->toDateString())->sum('qty');
                $status = $tot<=0?'out':($tot<5?'low':'in_stock');
                AvailabilityState::updateOrCreate(['pharmacy_id'=>$ph,'drug_id'=>$did],['status'=>$status,'price'=>optional(Drug::find($did))->price ?? 0]);
            }
            return ['ok'=>true];
        });
    }
}
