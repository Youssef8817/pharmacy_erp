<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class SaleItem extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    protected $fillable = ['sale_id', 'branch_id', 'drug_id', 'stock_batch_id', 'qty', 'unit_price', 'unit_cost', 'returned_qty'];

    protected $casts = [
        'qty' => 'integer',
        'unit_price' => 'decimal:2',
        'unit_cost' => 'decimal:2',
        'returned_qty' => 'integer',
    ];

    public function sale()
    {
        return $this->belongsTo(Sale::class);
    }

    public function drug()
    {
        return $this->belongsTo(Drug::class);
    }

    public function batch()
    {
        return $this->belongsTo(StockBatch::class, 'stock_batch_id');
    }

    public function branch()
    {
        return $this->belongsTo(PharmacyBranch::class, 'branch_id');
    }
}
