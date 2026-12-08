<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
class Reservation extends Model {
    protected $fillable = ['pharmacy_id','drug_id','qty','patient_name','phone','status','expires_at'];
    protected $casts = ['expires_at' => 'datetime'];
}
