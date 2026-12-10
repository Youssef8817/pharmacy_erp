<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('availability_state', function (Blueprint $table) {
            $table->index(['updated_at', 'id']);
        });
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'drug_id', 'expiry_date']);
        });
    }

    public function down(): void
    {
        Schema::table('availability_state', function (Blueprint $table) {
            $table->dropIndex(['updated_at', 'id']);
        });
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->dropIndex(['pharmacy_id', 'drug_id', 'expiry_date']);
        });
    }
};
