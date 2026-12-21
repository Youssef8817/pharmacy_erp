<?php

namespace Database\Seeders;

use App\Models\Drug;
use Illuminate\Database\Seeder;

class DrugSeeder extends Seeder
{
    public function run(): void
    {
        for ($i = 1; $i <= 300; $i++) {
            $form = ['tablet', 'capsule', 'syrup'][$i % 3];
            Drug::create([
                'name_ar' => 'دواء '.$i,
                'name_en' => 'Drug '.$i,
                'active_ingredient' => 'ingredient '.($i % 20),
                'form' => $form,
                'image_url' => DemoImages::drug($form, $i),
                'strength' => ($i % 5 + 1).'00mg',
                'price' => rand(1000, 50000) / 100,
                'barcodes' => ['622'.str_pad($i, 9, '0', STR_PAD_LEFT)],
                'deleted' => false,
            ]);
        }
    }
}
