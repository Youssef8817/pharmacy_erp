<?php
namespace App\Http\Controllers;
use App\Models\Reservation;
use Illuminate\Http\Request;
class ReservationController extends Controller {
    public function store(Request $r) {
        $r->validate(['pharmacy_id'=>'required','drug_id'=>'required','qty'=>'required|integer','patient_name'=>'nullable','phone'=>'nullable']);
        return Reservation::create(array_merge($r->only('pharmacy_id','drug_id','qty','patient_name','phone'),['status'=>'pending','expires_at'=>now()->addHours(2)]));
    }
    public function show($id) { return Reservation::findOrFail($id); }
    public function accept($id) {
        $res = Reservation::findOrFail($id);
        $res->update(['status'=>'accepted']);
        return $res;
    }
    public function reject($id) {
        $res = Reservation::findOrFail($id);
        $res->update(['status'=>'rejected']);
        return $res;
    }
}
