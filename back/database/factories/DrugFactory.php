<?php

namespace Database\Factories;

use App\Models\Drug;
use Illuminate\Database\Eloquent\Factories\Factory;

class DrugFactory extends Factory
{
    protected $model = Drug::class;

    public function definition(): array
    {
        $forms = ['tablet', 'capsule', 'syrup', 'injection', 'cream', 'drops'];
        $strengths = ['250mg', '500mg', '1g', '10mg', '20mg', '5ml', '10ml'];

        return [
            'name_ar' => fake()->unique()->word().' '.fake()->numberBetween(1, 100),
            'name_en' => fake()->unique()->word().' '.fake()->numberBetween(1, 100),
            'active_ingredient' => fake()->optional()->word(),
            'form' => fake()->randomElement($forms),
            'strength' => fake()->randomElement($strengths),
            'price' => fake()->randomFloat(2, 5, 500),
            'barcodes' => [fake()->ean13()],
            'deleted' => false,
        ];
    }
}
