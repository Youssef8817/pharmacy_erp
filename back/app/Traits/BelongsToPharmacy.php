<?php

namespace App\Traits;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Auth;
use function request;

trait BelongsToPharmacy
{
    protected static function bootBelongsToPharmacy(): void
    {
        static::addGlobalScope('pharmacy', function (Builder $builder) {
            // Skip scope during console commands (seeding, migrations, etc.)
            if (app()->runningInConsole()) {
                return;
            }

            $req = request();
            if (! $req) {
                return;
            }

            // Only apply scope for authenticated API requests (Bearer token)
            $authHeader = $req->header('Authorization');
            if (! $authHeader || ! str_starts_with($authHeader, 'Bearer ')) {
                return;
            }

            $user = $req->user('sanctum');
            if (! $user) {
                return;
            }

            $table = $builder->getModel()->getTable();
            static $hasPharmacy = [];
            $hasPharmacy[$table] ??= Schema::hasColumn($table, 'pharmacy_id');

            $pharmacyId = $user->activePharmacyId();
            if ($pharmacyId && $hasPharmacy[$table]) {
                $builder->where($table.'.pharmacy_id', $pharmacyId);
            }
        });
    }
}
