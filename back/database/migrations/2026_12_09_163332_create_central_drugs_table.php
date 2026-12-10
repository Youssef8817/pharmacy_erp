<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('central_drugs', function (Blueprint $table) {
            $table->id();
            $table->string('name_ar');
            $table->string('name_en')->nullable();
            $table->string('active_ingredient')->nullable();
            $table->string('form')->nullable(); // tablet, capsule, syrup, etc.
            $table->string('strength')->nullable(); // 500mg, 10ml, etc.
            $table->json('barcodes')->nullable(); // array of barcode strings
            $table->boolean('deleted')->default(false);
            $table->timestamps();

            $table->index('name_ar');
            $table->index('active_ingredient');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('central_drugs');
    }
};
