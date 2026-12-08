<?php
namespace App\Http\Controllers;
use App\Models\Supplier;
use Illuminate\Http\Request;
class SupplierController extends Controller {
    public function index() { return Supplier::where('pharmacy_id',auth()->user()->pharmacy_id)->get(); }
    public function store(Request $r) { $r->validate(['name'=>'required']); return Supplier::create(array_merge($r->only('name','phone','email','address'),['pharmacy_id'=>auth()->user()->pharmacy_id])); }
    public function show(Supplier $supplier) { return $supplier; }
    public function update(Request $r, Supplier $supplier) { $supplier->update($r->only('name','phone','email','address')); return $supplier; }
    public function destroy(Supplier $supplier) { $supplier->delete(); return response()->json(['ok'=>true]); }
}
class PurchaseController extends Controller {
    public function store(Request $r) {
        $r->validate(['supplier_id'=>'nullable','items'=>'required|array']);
        $ph = auth()->user()->pharmacy_id;
        return \DB::transaction(function() use ($r,$ph) {
            $inv = \App\Models\PurchaseInvoice::create(['pharmacy_id'=>$ph,'supplier_id'=>$r->supplier_id,'total'=>0]);
            $total=0;
            foreach ($r->items as $it) {
                \App\Models\PurchaseItem::create(['purchase_invoice_id'=>$inv->id,'drug_id'=>$it['drug_id'],'qty'=>$it['qty'],'unit_cost'=>$it['unit_cost']??0]);
                $b = \App\Models\StockBatch::create(['pharmacy_id'=>$ph,'drug_id'=>$it['drug_id'],'batch_no'=>$it['batch_no']??'B'.time(),'expiry_date'=>$it['expiry_date'],'qty'=>$it['qty']]);
                \App\Models\StockMovement::create(['pharmacy_id'=>$ph,'drug_id'=>$it['drug_id'],'stock_batch_id'=>$b->id,'type'=>'purchase','qty_change'=>$it['qty'],'ref'=>'invoice '.$inv->id]);
                $total += ($it['unit_cost']??0)*$it['qty'];
            }
            $inv->update(['total'=>$total,'received_at'=>now()]);
            // refresh availability for purchased drugs
            foreach (collect($r->items)->pluck('drug_id')->unique() as $did) {
                $tot = \App\Models\StockBatch::where('pharmacy_id',$ph)->where('drug_id',$did)->where('expiry_date','>=',now()->toDateString())->sum('qty');
                $status = $tot<=0?'out':($tot<5?'low':'in_stock');
                \App\Models\AvailabilityState::updateOrCreate(['pharmacy_id'=>$ph,'drug_id'=>$did],['status'=>$status,'price'=>optional(\App\Models\Drug::find($did))->price ?? 0]);
            }
            return $inv;
        });
    }
}
