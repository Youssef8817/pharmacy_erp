<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('availability_state', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $table->foreignId('drug_id')->constrained('drugs');
            $table->string('status');
            $table->decimal('price', 12, 2)->default(0);
            $table->timestamps();
            $table->unique(['pharmacy_id', 'drug_id']);
        });
        Schema::create('api_clients', function (Blueprint $table) {
            $table->id();
            $table->string('key')->unique();
            $table->string('consumer_name');
            $table->integer('rate_limit')->default(60);
            $table->timestamps();
        });
        Schema::create('reservations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $table->foreignId('drug_id')->constrained('drugs');
            $table->integer('qty');
            $table->string('patient_name')->nullable();
            $table->string('phone')->nullable();
            $table->string('status')->default('pending');
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reservations');
        Schema::dropIfExists('api_clients');
        Schema::dropIfExists('availability_state');
    }
};
