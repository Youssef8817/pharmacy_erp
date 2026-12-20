<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Index for drugs search by name
        Schema::table('drugs', function (Blueprint $table) {
            $table->index('name_ar', 'drugs_name_ar_index');
            $table->index('name_en', 'drugs_name_en_index');
        });
    }

    public function down(): void
    {
        Schema::table('drugs', function (Blueprint $table) {
            $table->dropIndex('drugs_name_ar_index');
            $table->dropIndex('drugs_name_en_index');
        });
    }
};
