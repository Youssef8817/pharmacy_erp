<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class StockBatch extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    protected $fillable = ['pharmacy_id', 'branch_id', 'drug_id', 'batch_no', 'expiry_date', 'qty'];

    protected $casts = [
        'expiry_date' => 'date',
        'qty' => 'integer',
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
