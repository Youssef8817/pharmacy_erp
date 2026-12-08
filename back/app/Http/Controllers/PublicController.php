<?php
namespace App\Http\Controllers;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\AvailabilityState;
use Illuminate\Http\Request;
class PublicController extends Controller {
    public function drugs(Request $r) {
        $cursor=$r->query('cursor'); $q=Drug::where('deleted',false)->orderBy('id'); if($cursor){ $q->where('id','>',$cursor); } $items=$q->limit(50)->get(); $next=$items->last()?->id; return ['items'=>$items,'next_cursor'=>$next,'has_more'=>$items->count()===50];
    }
    public function pharmacies(Request $r) {
        $cursor=$r->query('cursor'); $q=Pharmacy::where('is_published',true)->orderBy('id'); if($cursor){ $q->where('id','>',$cursor); } $items=$q->limit(50)->get(); $next=$items->last()?->id; return ['items'=>$items,'next_cursor'=>$next,'has_more'=>$items->count()===50];
    }
    public function availabilityChanges(Request $r) {
        $cursor=$r->query('cursor'); $limit=min((int)$r->query('limit',500),500);
        $q=AvailabilityState::whereHas('pharmacy', fn($p)=>$p->where('is_published',true))->orderBy('updated_at')->orderBy('id');
        if($cursor){ [$u,$i]=explode('|',$cursor); $q->where(function($w) use($u,$i){ $w->where('updated_at','>',$u)->orWhere(function($w2) use($u,$i){ $w2->where('updated_at',$u)->where('id','>',$i); }); }); }
        $rows=$q->limit($limit)->get(); $last=$rows->last();
        return ['items'=>$rows,'next_cursor'=>$last?($last->updated_at.'|'.$last->id):null,'has_more'=>$rows->count()===$limit];
    }
    public function togglePublish() {
        $p=Pharmacy::find(auth()->user()->pharmacy_id); if(!$p) abort(404); $p->is_published=!$p->is_published; $p->save(); return ['is_published'=>$p->is_published];
    }
}
