<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class StocktakeItem extends Model
{
    use HasFactory;

    protected $fillable = ['stocktake_id', 'drug_id', 'stock_batch_id', 'system_qty', 'actual_qty', 'difference', 'cost_value', 'reason'];

    protected $casts = [
        'system_qty' => 'integer',
        'actual_qty' => 'integer',
        'difference' => 'integer',
        'cost_value' => 'decimal:2',
    ];

    public function stocktake()
    {
        return $this->belongsTo(Stocktake::class);
    }

    public function drug()
    {
        return $this->belongsTo(Drug::class);
    }

    public function batch()
    {
        return $this->belongsTo(StockBatch::class, 'stock_batch_id');
    }
}
