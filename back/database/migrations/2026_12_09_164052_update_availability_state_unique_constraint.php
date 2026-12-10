<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('availability_state', function (Blueprint $table) {
            // Drop old unique constraint
            $table->dropUnique(['pharmacy_id', 'drug_id']);
            // Add new unique constraint on branch_id + drug_id
            $table->unique(['branch_id', 'drug_id'], 'availability_state_branch_drug_unique');
        });
    }

    public function down(): void
    {
        Schema::table('availability_state', function (Blueprint $table) {
            $table->dropUnique('availability_state_branch_drug_unique');
            $table->unique(['pharmacy_id', 'drug_id']);
        });
    }
};
