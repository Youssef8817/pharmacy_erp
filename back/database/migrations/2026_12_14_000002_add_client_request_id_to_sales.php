<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('sales', function (Blueprint $table) {
            $table->string('client_request_id', 100)->nullable()->after('status');
            // A retried POS submission (same key, same pharmacy) must never
            // create a second invoice or deduct stock twice.
            $table->unique(['pharmacy_id', 'client_request_id'], 'sales_pharmacy_client_request_unique');
        });
    }

    public function down(): void
    {
        Schema::table('sales', function (Blueprint $table) {
            $table->dropUnique('sales_pharmacy_client_request_unique');
            $table->dropColumn('client_request_id');
        });
    }
};
