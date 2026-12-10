<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class AvailabilityState extends Model
{
    use HasFactory;

    protected $table = 'availability_state';

    protected $fillable = ['pharmacy_id', 'branch_id', 'drug_id', 'status', 'previous_status', 'price'];

    protected $casts = [
        'price' => 'decimal:2',
    ];

    public function pharmacy()
    {
        return $this->belongsTo(Pharmacy::class);
    }

    public function branch()
    {
        return $this->belongsTo(PharmacyBranch::class, 'branch_id');
    }

    public function drug()
    {
        return $this->belongsTo(Drug::class);
    }
}
