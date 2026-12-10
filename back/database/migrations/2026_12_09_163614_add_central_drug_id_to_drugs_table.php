<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('drugs', function (Blueprint $table) {
            $table->foreignId('central_drug_id')->nullable()->constrained('central_drugs')->nullOnDelete()->after('id');
            $table->index('central_drug_id');
        });
    }

    public function down(): void
    {
        Schema::table('drugs', function (Blueprint $table) {
            $table->dropConstrainedForeignId('central_drug_id');
        });
    }
};
