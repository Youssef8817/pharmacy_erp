<?php

namespace Database\Factories;

use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\Pharmacy;
use Illuminate\Database\Eloquent\Factories\Factory;

class AvailabilityStateFactory extends Factory
{
    protected $model = AvailabilityState::class;

    public function definition(): array
    {
        $status = fake()->randomElement(['in_stock', 'low', 'out']);

        return [
            'pharmacy_id' => Pharmacy::factory(),
            'drug_id' => Drug::factory(),
            'status' => $status,
            'price' => fake()->randomFloat(2, 5, 500),
            'previous_status' => fake()->optional()->randomElement(['in_stock', 'low', 'out']),
        ];
    }
}
