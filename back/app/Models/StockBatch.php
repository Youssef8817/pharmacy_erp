<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class StockBatch extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    protected $fillable = ['pharmacy_id', 'branch_id', 'supplier_id', 'drug_id', 'batch_no', 'production_date', 'expiry_date', 'qty', 'unit_cost', 'initial_qty', 'reserved_qty'];

    protected $casts = [
        'expiry_date' => 'date',
        'production_date' => 'date',
        'qty' => 'integer',
        'unit_cost' => 'decimal:2',
        'initial_qty' => 'integer',
        'reserved_qty' => 'integer',
    ];

    public function drug()
    {
        return $this->belongsTo(Drug::class);
    }

    public function branch()
    {
        return $this->belongsTo(PharmacyBranch::class, 'branch_id');
    }
}
