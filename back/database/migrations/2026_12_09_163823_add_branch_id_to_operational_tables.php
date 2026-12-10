<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Stock Batches
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });

        // Stock Movements
        Schema::table('stock_movements', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });

        // Sales
        Schema::table('sales', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });

        // Sale Items
        Schema::table('sale_items', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('sale_id');
            $table->index('branch_id');
        });

        // Purchase Invoices
        Schema::table('purchase_invoices', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });

        // Purchase Items
        Schema::table('purchase_items', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('purchase_invoice_id');
            $table->index('branch_id');
        });

        // Suppliers
        Schema::table('suppliers', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });

        // Reservations
        Schema::table('reservations', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });

        // Availability State
        Schema::table('availability_state', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            // Unique constraint will be added after data migration
            $table->index('branch_id');
        });

        // Users (staff assignment to branch)
        Schema::table('users', function (Blueprint $table) {
            $table->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete()->after('pharmacy_id');
            $table->index('branch_id');
        });
    }

    public function down(): void
    {
        $tables = [
            'stock_batches', 'stock_movements', 'sales', 'sale_items',
            'purchase_invoices', 'purchase_items', 'suppliers',
            'reservations', 'availability_state', 'users',
        ];

        foreach ($tables as $table) {
            Schema::table($table, function (Blueprint $t) {
                $t->dropConstrainedForeignId('branch_id');
                $t->dropIndex([$table.'_branch_id_index'] ?? 'branch_id');
            });
        }
    }
};
