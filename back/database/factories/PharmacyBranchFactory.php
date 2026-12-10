<?php

namespace Database\Factories;

use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use Illuminate\Database\Eloquent\Factories\Factory;

class PharmacyBranchFactory extends Factory
{
    protected $model = PharmacyBranch::class;

    public function definition(): array
    {
        return [
            'pharmacy_id' => Pharmacy::factory(),
            'name' => $this->faker->company.' Branch',
            'address' => $this->faker->streetAddress,
            'lat' => $this->faker->latitude,
            'lng' => $this->faker->longitude,
            'phone' => $this->faker->phoneNumber,
            'is_24h' => $this->faker->boolean,
            'working_hours' => [
                'mon' => ['open' => '09:00', 'close' => '21:00'],
                'tue' => ['open' => '09:00', 'close' => '21:00'],
                'wed' => ['open' => '09:00', 'close' => '21:00'],
                'thu' => ['open' => '09:00', 'close' => '21:00'],
                'fri' => ['open' => '09:00', 'close' => '21:00'],
                'sat' => ['open' => '09:00', 'close' => '18:00'],
                'sun' => ['open' => '10:00', 'close' => '16:00'],
            ],
            'is_published' => false,
        ];
    }
}
