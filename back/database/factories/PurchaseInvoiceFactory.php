<?php

namespace Database\Factories;

use App\Models\Pharmacy;
use App\Models\PurchaseInvoice;
use App\Models\Supplier;
use Illuminate\Database\Eloquent\Factories\Factory;

class PurchaseInvoiceFactory extends Factory
{
    protected $model = PurchaseInvoice::class;

    public function definition(): array
    {
        return [
            'pharmacy_id' => Pharmacy::factory(),
            'supplier_id' => Supplier::factory(),
            'total' => fake()->randomFloat(2, 100, 10000),
            'received_at' => fake()->optional()->dateTimeBetween('-30 days', 'now'),
        ];
    }
}
