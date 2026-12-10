<?php

namespace Database\Factories;

use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\StockBatch;
use Illuminate\Database\Eloquent\Factories\Factory;

class StockBatchFactory extends Factory
{
    protected $model = StockBatch::class;

    public function definition(): array
    {
        return [
            'pharmacy_id' => Pharmacy::factory(),
            'drug_id' => Drug::factory(),
            'batch_no' => 'BATCH-'.fake()->unique()->numberBetween(1000, 9999),
            'expiry_date' => fake()->dateTimeBetween('+30 days', '+2 years')->format('Y-m-d'),
            'qty' => fake()->numberBetween(1, 100),
        ];
    }
}
