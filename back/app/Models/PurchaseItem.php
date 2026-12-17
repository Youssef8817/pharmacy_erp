<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class PurchaseItem extends Model
{
    use BelongsToPharmacy, HasFactory, SoftDeletes;

    protected $fillable = ['purchase_invoice_id', 'branch_id', 'drug_id', 'stock_batch_id', 'batch_no', 'expiry_date', 'qty', 'unit_cost', 'returned_qty'];

    protected $casts = [
        'qty' => 'integer',
        'unit_cost' => 'decimal:2',
        'expiry_date' => 'date',
        'returned_qty' => 'integer',
    ];

    public function invoice()
    {
        return $this->belongsTo(PurchaseInvoice::class);
    }

    public function drug()
    {
        return $this->belongsTo(Drug::class);
    }

    public function branch()
    {
        return $this->belongsTo(PharmacyBranch::class, 'branch_id');
    }
}
