<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('pharmacies', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('address')->nullable();
            $table->decimal('lat', 10, 7)->nullable();
            $table->decimal('lng', 10, 7)->nullable();
            $table->string('phone')->nullable();
            $table->boolean('is_24h')->default(false);
            $table->json('working_hours')->nullable();
            $table->boolean('is_published')->default(false);
            $table->timestamp('last_activity_at')->nullable();
            $table->timestamps();
        });
        // users table created by default Laravel migration; altered below via separate migration
    }
    public function down(): void {
        Schema::dropIfExists('users');
        Schema::dropIfExists('pharmacies');
    }
};
