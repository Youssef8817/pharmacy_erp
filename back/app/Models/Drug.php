<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
class Drug extends Model {
    protected $fillable = ['name_ar','name_en','active_ingredient','form','strength','price','barcodes','deleted'];
    protected $casts = ['barcodes' => 'array', 'price' => 'decimal:2', 'deleted' => 'boolean'];
}
