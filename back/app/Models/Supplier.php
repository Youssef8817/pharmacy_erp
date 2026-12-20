<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Supplier extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    protected $fillable = ['pharmacy_id', 'name', 'phone', 'email', 'address', 'tax_id', 'contact_person', 'notes', 'opening_balance', 'status'];

    protected $casts = [
        'opening_balance' => 'decimal:2',
    ];
}
