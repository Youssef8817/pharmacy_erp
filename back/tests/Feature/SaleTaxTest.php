<?php

namespace Tests\Feature;

use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\StockBatch;
use App\Services\SaleService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SaleTaxTest extends TestCase
{
    use RefreshDatabase;

    public function test_sale_total_includes_tax(): void
    {
        $pharmacy = Pharmacy::factory()->create();
        $drug = Drug::factory()->create(['price' => 100.00]);
        StockBatch::create([
            'pharmacy_id' => $pharmacy->id,
            'drug_id' => $drug->id,
            'batch_no' => 'B1',
            'expiry_date' => now()->addYear(),
            'qty' => 10,
            'initial_qty' => 10,
            'unit_cost' => 40.00,
        ]);

        $sale = app(SaleService::class)->createSale(
            $pharmacy->id,
            [['drug_id' => $drug->id, 'qty' => 2]],
            0,
            ['method' => 'cash', 'cash_amount' => 215.00],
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
        $pharmacy = Pharmacy::factory()->create();
        $drug = Drug::factory()->create(['price' => 100.00]);
        StockBatch::create([
            'pharmacy_id' => $pharmacy->id,
            'drug_id' => $drug->id,
            'batch_no' => 'B1',
            'expiry_date' => now()->addYear(),
            'qty' => 10,
            'initial_qty' => 10,
            'unit_cost' => 40.00,
        ]);

        $sale = app(SaleService::class)->createSale(
            $pharmacy->id,
            [['drug_id' => $drug->id, 'qty' => 2]],
            20.00,
            ['method' => 'cash', 'cash_amount' => 190.00],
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
}
