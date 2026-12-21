<?php

namespace Database\Seeders;

use App\Models\Pharmacy;
use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * Minimal standalone demo accounts (optional — not called by DatabaseSeeder).
 *
 * Run: php artisan db:seed --class=PharmacySeeder
 *
 * Single pharmacy, so no slug is needed: one email rule for every role,
 * {role}@pharmacy.test — owner@/pharmacist@/cashier@pharmacy.test.
 * Password is plain text on purpose: the User model casts `password`
 * as `hashed`. Demo only — never seed these credentials in production.
 */
class PharmacySeeder extends Seeder
{
    public function run(): void
    {
        $pharmacy = Pharmacy::firstOrCreate(
            ['name' => 'صيدلية نموذجية'],
            ['address' => 'بغداد', 'is_published' => false, 'image_url' => DemoImages::pharmacy(0)],
        );

        $accounts = [
            'owner' => 'Owner',
            'pharmacist' => 'Pharmacist',
            'cashier' => 'Cashier',
        ];

        foreach ($accounts as $role => $name) {
            User::updateOrCreate(
                ['email' => "{$role}@pharmacy.test"],
                [
                    'name' => $name,
                    'password' => 'password',
                    'role' => $role,
                    'pharmacy_id' => $pharmacy->id,
                ],
            );
        }
    }
}
