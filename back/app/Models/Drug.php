<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Drug extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = ['pharmacy_id', 'central_drug_id', 'name_ar', 'name_en', 'active_ingredient', 'form', 'strength', 'category', 'manufacturer', 'unit', 'sell_by_unit', 'min_stock', 'image_url', 'is_local', 'is_active', 'price', 'barcodes', 'deleted'];

    protected $casts = [
        'barcodes' => 'array',
        'price' => 'decimal:2',
        'deleted' => 'boolean',
        'sell_by_unit' => 'boolean',
        'is_local' => 'boolean',
        'is_active' => 'boolean',
        'min_stock' => 'integer',
    ];

    public function centralDrug()
    {
        return $this->belongsTo(CentralDrug::class, 'central_drug_id');
    }
}
