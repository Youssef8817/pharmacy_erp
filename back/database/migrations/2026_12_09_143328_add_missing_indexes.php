<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Composite index for cursor pagination on availability_state
        Schema::table('availability_state', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'drug_id', 'updated_at'], 'availability_state_pharmacy_drug_updated_at_index');
        });

        // Unique constraint on stock_batches(batch_no, pharmacy_id)
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->unique(['pharmacy_id', 'batch_no'], 'stock_batches_pharmacy_batch_no_unique');
        });

        // Index on reservations.expires_at for expireOldReservations
        Schema::table('reservations', function (Blueprint $table) {
            $table->index('expires_at', 'reservations_expires_at_index');
        });
    }

    public function down(): void
    {
        Schema::table('availability_state', function (Blueprint $table) {
            $table->dropIndex('availability_state_pharmacy_drug_updated_at_index');
        });

        Schema::table('stock_batches', function (Blueprint $table) {
            $table->dropUnique('stock_batches_pharmacy_batch_no_unique');
        });

        Schema::table('reservations', function (Blueprint $table) {
            $table->dropIndex('reservations_expires_at_index');
        });
    }
};
