<?php

namespace Database\Factories;

use App\Models\Drug;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use Illuminate\Database\Eloquent\Factories\Factory;

class PurchaseItemFactory extends Factory
{
    protected $model = PurchaseItem::class;

    public function definition(): array
    {
        return [
            'purchase_invoice_id' => PurchaseInvoice::factory(),
            'drug_id' => Drug::factory(),
            'qty' => fake()->numberBetween(1, 100),
            'unit_cost' => fake()->randomFloat(2, 5, 500),
        ];
    }
}
