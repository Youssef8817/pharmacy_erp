<?php

namespace Database\Factories;

use App\Models\Pharmacy;
use Illuminate\Database\Eloquent\Factories\Factory;

class PharmacyFactory extends Factory
{
    protected $model = Pharmacy::class;

    public function definition(): array
    {
        return [
            'name' => fake()->company().' Pharmacy',
            'address' => fake()->address(),
            'lat' => fake()->latitude(24.0, 31.0),
            'lng' => fake()->longitude(25.0, 35.0),
            'phone' => fake()->phoneNumber(),
            'is_24h' => fake()->boolean(20),
            'working_hours' => [
                'sat' => ['09:00', '22:00'],
                'sun' => ['09:00', '22:00'],
                'mon' => ['09:00', '22:00'],
                'tue' => ['09:00', '22:00'],
                'wed' => ['09:00', '22:00'],
                'thu' => ['09:00', '22:00'],
                'fri' => ['14:00', '22:00'],
            ],
            'is_published' => fake()->boolean(30),
            'last_activity_at' => fake()->optional()->dateTimeBetween('-30 days', 'now'),
        ];
    }
}
