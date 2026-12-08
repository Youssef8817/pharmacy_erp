<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
class AvailabilityState extends Model {
    protected $fillable = ['pharmacy_id','drug_id','status','price'];
    protected $casts = ['price' => 'decimal:2'];
}
