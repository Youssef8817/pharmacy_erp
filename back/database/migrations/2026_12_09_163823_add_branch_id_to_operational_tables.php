<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // فرع واحد فقط في MVP: لا توجد أعمدة branch_id على الجداول التشغيلية.
        // يتم التقسيم حسب pharmacy_id مباشرة.
    }

    public function down(): void
    {
        $tables = [
            'stock_batches', 'stock_movements', 'sales', 'sale_items',
            'purchase_invoices', 'purchase_items', 'suppliers',
            'reservations', 'availability_state', 'users',
        ];

        foreach ($tables as $table) {
            Schema::table($table, function (Blueprint $t) use ($table) {
                if (Schema::hasColumn($table, 'branch_id')) {
                    $t->dropIndex([$table.'_branch_id_index'] ?? 'branch_id');
                    // Retain branch_id column to avoid historical data loss on rollback.
                    // Columns are left nullable; application no longer reads them.
                }
            });
        }
    }
};
