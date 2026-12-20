<?php

namespace Tests\Feature;

use App\Exceptions\InsufficientStockException;
use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\Sale;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\User;
use App\Services\AvailabilityService;
use App\Services\SaleService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

class PosCalcTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected PharmacyBranch $branch;

    protected User $user;

    protected Drug $drug1;

    protected Drug $drug2;

    protected SaleService $saleService;

    protected AvailabilityService $availability;

    protected function setUp(): void
    {
        parent::setUp();
        $this->saleService = app(SaleService::class);
        $this->availability = app(AvailabilityService::class);

        $this->pharmacy = Pharmacy::factory()->create();
        $this->branch = PharmacyBranch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
        ]);
        $this->user = User::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'role' => 'cashier',
        ]);

        $this->drug1 = Drug::factory()->create(['price' => 100.00]);
        $this->drug2 = Drug::factory()->create(['price' => 50.00]);

        // Create stock batches
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug1->id,
            'qty' => 50,
            'expiry_date' => now()->addDays(100),
        ]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug2->id,
            'qty' => 30,
            'expiry_date' => now()->addDays(100),
        ]);
    }

    public function test_calculate_totals(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 2],
            ['drug_id' => $this->drug2->id, 'qty' => 3],
        ];

        $result = $this->saleService->calculateTotals($items);

        $this->assertEquals(350.00, $result['subtotal']); // 2*100 + 3*50
        $this->assertCount(2, $result['items']);
    }

    public function test_sale_without_discount(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 2],
            ['drug_id' => $this->drug2->id, 'qty' => 1],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 0);

        $this->assertEquals(250.00, $sale->total); // 2*100 + 1*50
        $this->assertEquals(0, $sale->discount);
        $this->assertCount(2, $sale->items);
    }

    public function test_sale_with_discount(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 2],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 20.00);

        $this->assertEquals(180.00, $sale->total); // 2*100 - 20
        $this->assertEquals(20.00, $sale->discount);
    }

    public function test_sale_with_tax_includes_tax_in_total(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 2],
        ];

        $sale = $this->saleService->createSale(
            $this->branch->id,
            $items,
            0,
            [],
            null,
            null,
            null,
            null,
            15.00,
        );

        $this->assertEquals(215.00, $sale->total); // 200 subtotal + 15 tax
        $this->assertEquals(15.00, $sale->tax_amount);
        $this->assertEquals(0, $sale->discount);
    }

    public function test_sale_discount_and_tax_combine(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 2],
        ];

        $sale = $this->saleService->createSale(
            $this->branch->id,
            $items,
            20.00,
            [],
            null,
            null,
            null,
            null,
            10.00,
        );

        $this->assertEquals(190.00, $sale->total); // 200 - 20 + 10
        $this->assertEquals(20.00, $sale->discount);
        $this->assertEquals(10.00, $sale->tax_amount);
    }

    public function test_discount_cannot_exceed_subtotal(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 1],
        ];

        $this->expectException(ValidationException::class);
        $this->saleService->createSale($this->branch->id, $items, 150.00); // Discount > subtotal (100)
    }

    public function test_discount_cannot_be_negative(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 1],
        ];

        $this->expectException(ValidationException::class);
        $this->saleService->createSale($this->branch->id, $items, -10.00);
    }

    public function test_discount_at_subtotal_makes_total_zero(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 1],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 100.00);

        $this->assertEquals(0, $sale->total);
        $this->assertEquals(100.00, $sale->discount);
    }

    public function test_sale_deducts_stock_fefo(): void
    {
        // Create two batches with different expiry dates
        $batch1 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug1->id,
            'batch_no' => 'BATCH-1',
            'expiry_date' => now()->addDays(200), // Later expiry
            'qty' => 10,
        ]);

        $batch2 = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug1->id,
            'batch_no' => 'BATCH-2',
            'expiry_date' => now()->addDays(50), // Sooner expiry
            'qty' => 10,
        ]);

        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 5],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 0);

        // Should deduct from batch2 (sooner expiry)
        $batch2->refresh();
        $batch1->refresh();

        $this->assertEquals(5, $batch2->qty); // 10 - 5
        $this->assertEquals(10, $batch1->qty); // Unchanged

        // Check sale items reference correct batch
        $saleItem = $sale->items->first();
        $this->assertEquals($batch2->id, $saleItem->stock_batch_id);
    }

    public function test_sale_creates_stock_movements(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 2],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 0);

        $movements = StockMovement::where('pharmacy_id', $this->pharmacy->id)
            ->where('drug_id', $this->drug1->id)
            ->where('type', 'sale')
            ->get();

        $this->assertCount(1, $movements);
        $this->assertEquals(-2, $movements->first()->qty_change);
        $this->assertStringContainsString('sale '.$sale->id, $movements->first()->ref);
    }

    public function test_return_sale_restores_stock(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 3],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 0);

        $batch = StockBatch::where('pharmacy_id', $this->pharmacy->id)
            ->where('drug_id', $this->drug1->id)
            ->first();

        $qtyAfterSale = $batch->qty;

        $this->saleService->returnSale($this->branch->id, $sale->id);

        $batch->refresh();
        $this->assertEquals($qtyAfterSale + 3, $batch->qty);

        // Check return movement
        $movements = StockMovement::where('pharmacy_id', $this->pharmacy->id)
            ->where('drug_id', $this->drug1->id)
            ->where('type', 'return')
            ->get();

        $this->assertCount(1, $movements);
        $this->assertEquals(3, $movements->first()->qty_change);
    }

    public function test_return_sale_updates_availability(): void
    {
        // Create stock with qty that will go from in_stock to low when selling
        StockBatch::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug1->id)
            ->update(['qty' => 12]); // Threshold is 10, so 12 is in_stock, selling 3 makes it 9 (low)

        $this->availability->updateAvailability($this->branch->id, $this->drug1->id);

        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 3],
        ];

        $sale = $this->saleService->createSale($this->branch->id, $items, 0);

        $stateBeforeReturn = AvailabilityState::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug1->id)
            ->first();

        // Status should be 'low' after sale
        $this->assertEquals('low', $stateBeforeReturn->status);

        $this->saleService->returnSale($this->branch->id, $sale->id);

        $stateAfterReturn = AvailabilityState::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug1->id)
            ->first();

        // Stock increased back to 12, status should be 'in_stock' again
        $this->assertEquals('in_stock', $stateAfterReturn->status);
        $this->assertEquals('low', $stateAfterReturn->previous_status);
    }

    public function test_insufficient_stock_throws_exception(): void
    {
        // Only 10 in stock
        StockBatch::where('branch_id', $this->branch->id)
            ->where('drug_id', $this->drug1->id)
            ->update(['qty' => 10]);

        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 15],
        ];

        $this->expectException(InsufficientStockException::class);
        $this->saleService->createSale($this->branch->id, $items, 0);
    }

    public function test_zero_qty_throws_exception(): void
    {
        $items = [
            ['drug_id' => $this->drug1->id, 'qty' => 0],
        ];

        $this->expectException(ValidationException::class);
        $this->saleService->createSale($this->branch->id, $items, 0);
    }
}
