<?php

namespace Tests\Feature;

use App\Exceptions\InsufficientStockException;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\StockBatch;
use App\Models\User;
use App\Services\FefoService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class FefoTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected PharmacyBranch $branch;

    protected User $user;

    protected Drug $drug;

    protected FefoService $fefo;

    protected function setUp(): void
    {
        parent::setUp();
        $this->fefo = app(FefoService::class);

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

    public function test_picks_oldest_expiry_first(): void
    {
        // Create batches with different expiry dates
        $batch1 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'batch_no' => 'BATCH-1',
            'expiry_date' => now()->addDays(100),
            'qty' => 10,
        ]);

        $batch2 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'batch_no' => 'BATCH-2',
            'expiry_date' => now()->addDays(50), // Expires sooner
            'qty' => 10,
        ]);

        $batch3 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'batch_no' => 'BATCH-3',
            'expiry_date' => now()->addDays(200),
            'qty' => 10,
        ]);

        $batches = $this->fefo->pickBatches($this->branch->id, $this->drug->id, 15);

        $this->assertCount(2, $batches);
        $this->assertEquals($batch2->id, $batches[0]->batch->id); // Soonest expiry first
        $this->assertEquals(10, $batches[0]->take);
        $this->assertEquals($batch1->id, $batches[1]->batch->id); // Second soonest
        $this->assertEquals(5, $batches[1]->take);
    }

    public function test_picks_by_id_when_expiry_dates_equal(): void
    {
        $batch1 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'batch_no' => 'BATCH-1',
            'expiry_date' => now()->addDays(100),
            'qty' => 10,
        ]);

        $batch2 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'batch_no' => 'BATCH-2',
            'expiry_date' => now()->addDays(100), // Same expiry
            'qty' => 10,
        ]);

        $batches = $this->fefo->pickBatches($this->branch->id, $this->drug->id, 15);

        $this->assertCount(2, $batches);
        $this->assertEquals($batch1->id, $batches[0]->batch->id); // Older ID first
    }

    public function test_throws_on_insufficient_stock(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 5,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->expectException(InsufficientStockException::class);
        $this->fefo->pickBatches($this->branch->id, $this->drug->id, 10);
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

        $validBatch = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 10,
            'expiry_date' => now()->addDays(100),
        ]);

        $batches = $this->fefo->pickBatches($this->branch->id, $this->drug->id, 5);

        $this->assertCount(1, $batches);
        $this->assertEquals($validBatch->id, $batches[0]->batch->id);
    }

    public function test_ignores_zero_qty_batches(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 0,
            'expiry_date' => now()->addDays(100),
        ]);

        $validBatch = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 10,
            'expiry_date' => now()->addDays(100),
        ]);

        $batches = $this->fefo->pickBatches($this->branch->id, $this->drug->id, 5);

        $this->assertCount(1, $batches);
        $this->assertEquals($validBatch->id, $batches[0]->batch->id);
    }

    public function test_get_total_available(): void
    {
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 10,
            'expiry_date' => now()->addDays(100),
        ]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 20,
            'expiry_date' => now()->addDays(100),
        ]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 100,
            'expiry_date' => now()->subDays(1), // Expired
        ]);

        $total = $this->fefo->getTotalAvailable($this->branch->id, $this->drug->id);

        $this->assertEquals(30, $total);
    }
}
