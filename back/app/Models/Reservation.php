<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Reservation extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    protected $fillable = ['pharmacy_id', 'branch_id', 'drug_id', 'stock_batch_id', 'qty', 'reserved_qty', 'patient_name', 'phone', 'status', 'expires_at', 'pickup_deadline'];

    protected $casts = [
        'qty' => 'integer',
        'reserved_qty' => 'integer',
        'expires_at' => 'datetime',
        'pickup_deadline' => 'datetime',
    ];

    public function drug()
    {
        return $this->belongsTo(Drug::class);
    }

    public function pharmacy()
    {
        return $this->belongsTo(Pharmacy::class);
    }

    public function branch()
    {
        return $this->belongsTo(PharmacyBranch::class, 'branch_id');
    }

    public function batch()
    {
        return $this->belongsTo(StockBatch::class, 'stock_batch_id');
    }
}
