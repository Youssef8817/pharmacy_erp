<?php

namespace Database\Factories;

use App\Models\Drug;
use App\Models\Sale;
use App\Models\SaleItem;
use Illuminate\Database\Eloquent\Factories\Factory;

class SaleItemFactory extends Factory
{
    protected $model = SaleItem::class;

    public function definition(): array
    {
        return [
            'sale_id' => Sale::factory(),
            'drug_id' => Drug::factory(),
            'stock_batch_id' => null,
            'qty' => fake()->numberBetween(1, 10),
            'unit_price' => fake()->randomFloat(2, 5, 500),
        ];
    }
}
