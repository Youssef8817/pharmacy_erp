<?php

namespace App\Traits;

use Illuminate\Database\Eloquent\Builder;

trait BelongsToPharmacy
{
    protected static function bootBelongsToPharmacy(): void
    {
        static::addGlobalScope('pharmacy', function (Builder $builder) {
            if (auth()->check()) {
                $user = auth()->user();

                // If user has branch_id, scope by branch
                if ($user->branch_id) {
                    $builder->where('branch_id', $user->branch_id);
                }
                // Otherwise scope by pharmacy_id (for owner/admin)
                elseif ($user->pharmacy_id) {
                    $builder->where('pharmacy_id', $user->pharmacy_id);
                }
            }
        });
    }
}
