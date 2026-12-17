<?php

namespace Tests\Feature;

use App\Models\Pharmacy;
use Database\Seeders\DemoDataSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use ReflectionMethod;
use Tests\TestCase;

class SeederLoginTest extends TestCase
{
    use RefreshDatabase;

    private function seedAccountsFor(Pharmacy $pharmacy, string $slug): void
    {
        $seeder = new DemoDataSeeder;
        $method = new ReflectionMethod($seeder, 'seedPharmacyAccounts');
        $method->setAccessible(true);
        $method->invoke($seeder, $pharmacy, $slug);
    }

    public function test_first_pharmacy_owner_is_reachable_as_owner_at_pharmacy_test(): void
    {
        $pharmacy = Pharmacy::create(['name' => 'صيدلية الشفاء']);

        $this->seedAccountsFor($pharmacy, 'al-shifa');

        $this->assertDatabaseHas('users', [
            'email' => 'owner@pharmacy.test',
            'role' => 'owner',
            'pharmacy_id' => $pharmacy->id,
        ]);
        $this->assertDatabaseHas('users', [
            'email' => 'al-shifa-owner@pharmacy.test',
            'role' => 'owner',
            'pharmacy_id' => $pharmacy->id,
        ]);

        // Regression: this login used to return 401 "Invalid credentials"
        // after the default `migrate:fresh --seed`, because the default
        // seeder only created the al-shifa- prefixed email.
        $this->postJson('/api/v1/login', [
            'email' => 'owner@pharmacy.test',
            'password' => 'password',
        ])->assertOk()
            ->assertJsonPath('user.email', 'owner@pharmacy.test')
            ->assertJsonPath('user.active_pharmacy_id', $pharmacy->id)
            ->assertJsonStructure(['token']);

        $this->postJson('/api/v1/login', [
            'email' => 'al-shifa-owner@pharmacy.test',
            'password' => 'password',
        ])->assertOk()
            ->assertJsonPath('user.email', 'al-shifa-owner@pharmacy.test');
    }

    public function test_owner_alias_is_not_created_for_other_pharmacies(): void
    {
        $first = Pharmacy::create(['name' => 'صيدلية الشفاء']);
        $second = Pharmacy::create(['name' => 'صيدلية النور']);

        $this->seedAccountsFor($first, 'al-shifa');
        $this->seedAccountsFor($second, 'al-noor');

        // Exactly one owner@pharmacy.test user, bound to the first pharmacy.
        $this->assertDatabaseHas('users', [
            'email' => 'owner@pharmacy.test',
            'pharmacy_id' => $first->id,
        ]);
        $this->assertDatabaseHas('users', [
            'email' => 'al-noor-owner@pharmacy.test',
            'pharmacy_id' => $second->id,
        ]);
    }
}
