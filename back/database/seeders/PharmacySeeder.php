<?php

namespace Database\Seeders;

use App\Models\Pharmacy;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class PharmacySeeder extends Seeder
{
    public function run(): void
    {
        $p = Pharmacy::create(['name' => 'صيدلية نموذجية', 'address' => 'بغداد', 'is_published' => false]);
        User::create(['name' => 'Owner', 'email' => 'owner@pharmacy.test', 'password' => Hash::make('password'), 'role' => 'owner', 'pharmacy_id' => $p->id]);
        User::create(['name' => 'Pharmacist', 'email' => 'pharm@pharmacy.test', 'password' => Hash::make('password'), 'role' => 'pharmacist', 'pharmacy_id' => $p->id]);
        User::create(['name' => 'Cashier', 'email' => 'cashier@pharmacy.test', 'password' => Hash::make('password'), 'role' => 'cashier', 'pharmacy_id' => $p->id]);
    }
}
