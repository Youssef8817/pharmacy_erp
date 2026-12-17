<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Expense extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    public const CATEGORIES = ['rent', 'utilities', 'salaries', 'maintenance', 'operations', 'other'];

    protected $fillable = ['pharmacy_id', 'branch_id', 'shift_id', 'user_id', 'category', 'amount', 'description', 'payment_method', 'expense_date', 'attachment_url'];

    protected $casts = [
        'amount' => 'decimal:2',
        'expense_date' => 'date',
    ];

    public function pharmacy()
    {
        return $this->belongsTo(Pharmacy::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function shift()
    {
        return $this->belongsTo(Shift::class);
    }
}
