<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $tables = [
            'stock_batches',
            'stock_movements',
            'sales',
            'sale_items',
            'purchase_invoices',
            'purchase_items',
            'suppliers',
            'reservations',
        ];

        foreach ($tables as $table) {
            if (Schema::hasTable($table)) {
                Schema::table($table, function (Blueprint $t) {
                    if (! Schema::hasColumn($t->getTable(), 'deleted_at')) {
                        $t->softDeletes();
                    }
                });
            }
        }

        // Drug already has 'deleted' boolean, add deleted_at for SoftDeletes
        if (Schema::hasTable('drugs') && ! Schema::hasColumn('drugs', 'deleted_at')) {
            Schema::table('drugs', function (Blueprint $t) {
                $t->softDeletes();
            });
        }
    }

    public function down(): void
    {
        $tables = [
            'stock_batches',
            'stock_movements',
            'sales',
            'sale_items',
            'purchase_invoices',
            'purchase_items',
            'suppliers',
            'reservations',
            'drugs',
        ];

        foreach ($tables as $table) {
            if (Schema::hasTable($table) && Schema::hasColumn($table, 'deleted_at')) {
                Schema::table($table, function (Blueprint $t) {
                    $t->dropSoftDeletes();
                });
            }
        }
    }
};
