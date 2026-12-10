<?php

namespace Tests\Feature;

use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\StockBatch;
use App\Models\User;
use App\Services\AvailabilityService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AvailabilityStateTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected PharmacyBranch $branch;

    protected User $user;

    protected Drug $drug;

    protected AvailabilityService $availability;

    protected function setUp(): void
    {
        parent::setUp();
        $this->availability = app(AvailabilityService::class);

        $this->pharmacy = Pharmacy::factory()->create();
        $this->branch = PharmacyBranch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
        ]);
        $this->user = User::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'role' => 'pharmacist',
        ]);
        $this->drug = Drug::factory()->create(['price' => 50.00]);
    }

    public function test_compute_status_out(): void
    {
        $status = $this->availability->computeStatus(0);
        $this->assertEquals('out', $status);
    }

    public function test_compute_status_low(): void
    {
        $status = $this->availability->computeStatus(5); // Below threshold (10)
        $this->assertEquals('low', $status);

        $status = $this->availability->computeStatus(9);
        $this->assertEquals('low', $status);

        $status = $this->availability->computeStatus(1);
        $this->assertEquals('low', $status);
    }

    public function test_compute_status_in_stock(): void
    {
        $status = $this->availability->computeStatus(10); // At threshold
        $this->assertEquals('in_stock', $status);

        $status = $this->availability->computeStatus(15);
        $this->assertEquals('in_stock', $status);

        $status = $this->availability->computeStatus(100);
        $this->assertEquals('in_stock', $status);
    }

    public function test_update_availability_creates_state(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);

        $changed = $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        $this->assertTrue($changed);

        $state = AvailabilityState::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug->id)
            ->first();

        $this->assertNotNull($state);
        $this->assertEquals('in_stock', $state->status);
        $this->assertEquals(50.00, $state->price);
        $this->assertNull($state->previous_status);
    }

    public function test_update_availability_updates_on_status_change(): void
    {
        // Start with high stock
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        // Reduce stock to low
        StockBatch::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug->id)
            ->update(['qty' => 5]);

        $changed = $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        $this->assertTrue($changed);

        $state = AvailabilityState::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug->id)
            ->first();

        $this->assertEquals('low', $state->status);
        $this->assertEquals('in_stock', $state->previous_status);
    }

    public function test_update_availability_no_change_returns_false(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        // Call again without changes
        $changed = $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        $this->assertFalse($changed);
    }

    public function test_update_availability_updates_price(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        // Update drug price
        $this->drug->update(['price' => 75.00]);

        $changed = $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        $this->assertTrue($changed);

        $state = AvailabilityState::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug->id)
            ->first();

        $this->assertEquals(75.00, $state->price);
    }

    public function test_ignores_expired_batches(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 100,
            'expiry_date' => now()->subDays(1), // Expired
        ]);

        $changed = $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        $state = AvailabilityState::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug->id)
            ->first();

        $this->assertEquals('out', $state->status);
    }
}
