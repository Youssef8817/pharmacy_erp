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
