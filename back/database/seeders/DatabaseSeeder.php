<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

/**
 * Entry point: php artisan migrate:fresh --seed
 *
 * Canonical demo accounts (password: password), one rule per pharmacy:
 * {slug}-{role}@pharmacy.test — e.g. al-shifa-owner@pharmacy.test,
 * al-shifa-pharmacist@pharmacy.test, al-shifa-cashier@pharmacy.test.
 * The first pharmacy's owner is also reachable as the short alias
 * owner@pharmacy.test (same pharmacy/branch, password: password).
 *
 * PharmacySeeder is an optional minimal alternative (owner@pharmacy.test
 * on its own empty pharmacy); run it explicitly with:
 * php artisan db:seed --class=PharmacySeeder
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            DemoDataSeeder::class,
        ]);
    }
}
