<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Drug extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = ['central_drug_id', 'name_ar', 'name_en', 'active_ingredient', 'form', 'strength', 'price', 'barcodes', 'deleted'];

    protected $casts = [
        'barcodes' => 'array',
        'price' => 'decimal:2',
        'deleted' => 'boolean',
    ];

    public function centralDrug()
    {
        return $this->belongsTo(CentralDrug::class, 'central_drug_id');
    }
}
