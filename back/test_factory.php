<?php

require __DIR__.'/vendor/autoload.php';

$app = require_once __DIR__.'/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\StockBatch;

$p = Pharmacy::factory()->create();
$d = Drug::factory()->create();
$b = StockBatch::factory()->create([
    'pharmacy_id' => $p->id,
    'drug_id' => $d->id,
    'qty' => 10,
    'expiry_date' => now()->addDays(100),
]);

echo "Pharmacy: {$p->id}\n";
echo "Drug: {$d->id}\n";
echo "Batch: {$b->id} qty: {$b->qty}\n";
echo 'Count: '.StockBatch::count()."\n";
