<?php

namespace Database\Factories;

use App\Models\ApiClient;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

class ApiClientFactory extends Factory
{
    protected $model = ApiClient::class;

    public function definition(): array
    {
        return [
            'key' => 'pk_'.Str::random(32),
            'consumer_name' => fake()->company().' App',
            'rate_limit' => fake()->numberBetween(30, 120),
        ];
    }
}
