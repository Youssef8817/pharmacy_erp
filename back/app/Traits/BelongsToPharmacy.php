<?php
namespace App\Traits;
use Illuminate\Database\Eloquent\Builder;

trait BelongsToPharmacy {
    protected static function bootBelongsToPharmacy() {
        static::addGlobalScope('pharmacy', function (Builder ) {
            if (auth()->check() && auth()->user()->pharmacy_id) {
                ->where('pharmacy_id', auth()->user()->pharmacy_id);
            }
        });
    }
}
