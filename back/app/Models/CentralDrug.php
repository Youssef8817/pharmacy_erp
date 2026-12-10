<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class CentralDrug extends Model
{
    use HasFactory;

    protected $fillable = ['name_ar', 'name_en', 'active_ingredient', 'form', 'strength', 'barcodes', 'deleted'];

    protected $casts = [
        'barcodes' => 'array',
        'deleted' => 'boolean',
    ];

    public function pharmacyDrugs()
    {
        return $this->hasMany(Drug::class, 'central_drug_id');
    }
}
