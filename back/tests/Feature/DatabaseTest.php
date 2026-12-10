<?php

namespace Tests\Feature;

use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\StockBatch;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DatabaseTest extends TestCase
{
    use RefreshDatabase;

    public function test_database_works(): void
    {
        $pharmacy = Pharmacy::factory()->create();
        $drug = Drug::factory()->create();
        $batch = StockBatch::factory()->create([
            'pharmacy_id' => $pharmacy->id,
            'drug_id' => $drug->id,
            'qty' => 10,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->assertEquals(1, StockBatch::count());
        $this->assertEquals(10, $batch->qty);
    }
}
