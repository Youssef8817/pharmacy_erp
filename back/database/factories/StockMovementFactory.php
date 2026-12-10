<?php

namespace Database\Factories;

use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\StockMovement;
use Illuminate\Database\Eloquent\Factories\Factory;

class StockMovementFactory extends Factory
{
    protected $model = StockMovement::class;

    public function definition(): array
    {
        $types = ['receive', 'sale', 'return', 'adjustment', 'purchase', 'reservation', 'reservation_expired'];

        return [
            'pharmacy_id' => Pharmacy::factory(),
            'drug_id' => Drug::factory(),
            'stock_batch_id' => null,
            'type' => fake()->randomElement($types),
            'qty_change' => fake()->numberBetween(-50, 50),
            'ref' => fake()->optional()->sentence(),
        ];
    }
}
