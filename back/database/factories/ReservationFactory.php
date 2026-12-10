<?php

namespace Database\Factories;

use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\Reservation;
use Illuminate\Database\Eloquent\Factories\Factory;

class ReservationFactory extends Factory
{
    protected $model = Reservation::class;

    public function definition(): array
    {
        return [
            'pharmacy_id' => Pharmacy::factory(),
            'drug_id' => Drug::factory(),
            'stock_batch_id' => null,
            'qty' => fake()->numberBetween(1, 10),
            'reserved_qty' => 0,
            'patient_name' => fake()->optional()->name(),
            'phone' => fake()->optional()->phoneNumber(),
            'status' => fake()->randomElement(['pending', 'accepted', 'rejected', 'expired']),
            'expires_at' => fake()->dateTimeBetween('now', '+2 hours'),
            'pickup_deadline' => null,
        ];
    }
}
