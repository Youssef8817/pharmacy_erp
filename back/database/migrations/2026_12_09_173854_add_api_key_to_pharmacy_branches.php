<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pharmacy_branches', function (Blueprint $table) {
            $table->string('api_key', 64)->nullable()->unique()->after('last_synced_at');
        });
    }

    public function down(): void
    {
        Schema::table('pharmacy_branches', function (Blueprint $table) {
            $table->dropColumn('api_key');
        });
    }
};
