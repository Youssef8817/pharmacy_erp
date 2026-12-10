<?php

namespace Tests\Feature;

use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use App\Models\Reservation;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\Supplier;
use App\Models\User;
use App\Traits\BelongsToPharmacy;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TenantIsolationTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacyA;

    protected Pharmacy $pharmacyB;

    protected PharmacyBranch $branchA;

    protected PharmacyBranch $branchB;

    protected User $userA;

    protected User $userB;

    protected Drug $drug;

    protected function setUp(): void
    {
        parent::setUp();

        $this->pharmacyA = Pharmacy::factory()->create(['name' => 'Pharmacy A']);
        $this->pharmacyB = Pharmacy::factory()->create(['name' => 'Pharmacy B']);

        $this->branchA = PharmacyBranch::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
        ]);
        $this->branchB = PharmacyBranch::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
        ]);

        $this->userA = User::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
            'branch_id' => $this->branchA->id,
            'role' => 'pharmacist',
        ]);

        $this->userB = User::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
            'branch_id' => $this->branchB->id,
            'role' => 'pharmacist',
        ]);

        $this->drug = Drug::factory()->create(['price' => 50.00]);
    }

    public function test_pharmacy_a_cannot_see_pharmacy_b_stock_batches(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
            'branch_id' => $this->branchA->id,
            'drug_id' => $this->drug->id,
            'qty' => 3, // Below threshold (5)
            'expiry_date' => now()->addDays(100),
        ]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
            'branch_id' => $this->branchB->id,
            'drug_id' => $this->drug->id,
            'qty' => 3, // Below threshold (5)
            'expiry_date' => now()->addDays(100),
        ]);

        // Auth as userA using Sanctum
        $token = $this->userA->createToken('test')->plainTextToken;

        $response = $this->withHeaders(['Authorization' => 'Bearer '.$token])
            ->getJson('/api/v1/stock/low');
        $response->assertOk();
        $data = $response->json();

        // Should only see pharmacy A's data
        $this->assertCount(1, $data);
        $this->assertEquals($this->drug->id, $data[0]['drug_id']);
    }

    public function test_pharmacy_a_cannot_see_pharmacy_b_stock_movements(): void
    {
        StockMovement::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
            'branch_id' => $this->branchA->id,
            'drug_id' => $this->drug->id,
            'type' => 'receive',
            'qty_change' => 10,
        ]);

        StockMovement::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
            'branch_id' => $this->branchB->id,
            'drug_id' => $this->drug->id,
            'type' => 'receive',
            'qty_change' => 20,
        ]);

        $token = $this->userA->createToken('test')->plainTextToken;

        $response = $this->withHeaders(['Authorization' => 'Bearer '.$token])
            ->getJson("/api/v1/reports/item-movement/{$this->drug->id}");
        $response->assertOk();
        $data = $response->json();

        $this->assertCount(1, $data);
        $this->assertEquals($this->pharmacyA->id, $data[0]['pharmacy_id']);
    }

    public function test_pharmacy_a_cannot_see_pharmacy_b_sales(): void
    {
        $saleA = Sale::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
            'branch_id' => $this->branchA->id,
            'total' => 100,
        ]);

        Sale::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
            'branch_id' => $this->branchB->id,
            'total' => 200,
        ]);

        $token = $this->userA->createToken('test')->plainTextToken;

        $response = $this->withHeaders(['Authorization' => 'Bearer '.$token])
            ->getJson('/api/v1/reports/sales-today');
        $response->assertOk();
        $data = $response->json();

        $this->assertCount(1, $data);
        $this->assertEquals($saleA->id, $data[0]['id']);
    }

    public function test_pharmacy_a_cannot_access_pharmacy_b_purchase_invoices(): void
    {
        $supplierA = Supplier::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
            'branch_id' => $this->branchA->id,
        ]);

        $supplierB = Supplier::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
            'branch_id' => $this->branchB->id,
        ]);

        PurchaseInvoice::factory()->create([
            'pharmacy_id' => $this->pharmacyA->id,
            'branch_id' => $this->branchA->id,
            'supplier_id' => $supplierA->id,
        ]);

        PurchaseInvoice::factory()->create([
            'pharmacy_id' => $this->pharmacyB->id,
            'branch_id' => $this->branchB->id,
            'supplier_id' => $supplierB->id,
        ]);

        $token = $this->userA->createToken('test')->plainTextToken;

        $response = $this->withHeaders(['Authorization' => 'Bearer '.$token])
            ->getJson('/api/v1/suppliers');
        $response->assertOk();
        $data = $response->json();

        $this->assertCount(1, $data);
        $this->assertEquals($supplierA->id, $data[0]['id']);
    }

    public function test_global_scope_applies_to_all_operational_models(): void
    {
        // Test models that should have BelongsToPharmacy trait
        // AvailabilityState is intentionally excluded - it's global for the public feed
        $models = [
            StockBatch::class,
            StockMovement::class,
            Sale::class,
            SaleItem::class,
            PurchaseInvoice::class,
            PurchaseItem::class,
            Supplier::class,
            Reservation::class,
        ];

        foreach ($models as $modelClass) {
            $this->assertTrue(
                in_array(BelongsToPharmacy::class, class_uses_recursive($modelClass)),
                "Model {$modelClass} should use BelongsToPharmacy trait"
            );
        }

        // Verify AvailabilityState does NOT have the trait
        $this->assertFalse(
            in_array(BelongsToPharmacy::class, class_uses_recursive(AvailabilityState::class)),
            'AvailabilityState should NOT use BelongsToPharmacy trait (global feed)'
        );

        // Verify Drug does NOT have the trait
        $this->assertFalse(
            in_array(BelongsToPharmacy::class, class_uses_recursive(Drug::class)),
            'Drug should NOT use BelongsToPharmacy trait (global catalog)'
        );

        // Verify Pharmacy does NOT have the trait
        $this->assertFalse(
            in_array(BelongsToPharmacy::class, class_uses_recursive(Pharmacy::class)),
            'Pharmacy should NOT use BelongsToPharmacy trait (tenant identifier)'
        );
    }
}
