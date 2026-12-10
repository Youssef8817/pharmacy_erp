<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Composite index for FEFO queries: branch_id, drug_id, expiry_date, qty
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->index(['branch_id', 'drug_id', 'expiry_date', 'qty'], 'stock_batches_branch_drug_expiry_qty_index');
        });

        // Composite index for availability feed: branch_id, drug_id, status
        Schema::table('availability_state', function (Blueprint $table) {
            $table->index(['branch_id', 'drug_id', 'status'], 'availability_state_branch_drug_status_index');
        });

        // Composite index for stock movements reports: branch_id, drug_id, type, created_at
        Schema::table('stock_movements', function (Blueprint $table) {
            $table->index(['branch_id', 'drug_id', 'type', 'created_at'], 'stock_movements_branch_drug_type_created_index');
        });

        // Index for drugs search by name
        Schema::table('drugs', function (Blueprint $table) {
            $table->index('name_ar', 'drugs_name_ar_index');
            $table->index('name_en', 'drugs_name_en_index');
        });

        // Index for reservations by branch and status
        Schema::table('reservations', function (Blueprint $table) {
            $table->index(['branch_id', 'status'], 'reservations_branch_status_index');
        });

        // Index for sales reports by branch and created_at
        Schema::table('sales', function (Blueprint $table) {
            $table->index(['branch_id', 'created_at'], 'sales_branch_created_index');
        });

        // Index for purchase invoices by branch and created_at
        Schema::table('purchase_invoices', function (Blueprint $table) {
            $table->index(['branch_id', 'created_at'], 'purchase_invoices_branch_created_index');
        });
    }

    public function down(): void
    {
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->dropIndex('stock_batches_branch_drug_expiry_qty_index');
        });

        Schema::table('availability_state', function (Blueprint $table) {
            $table->dropIndex('availability_state_branch_drug_status_index');
        });

        Schema::table('stock_movements', function (Blueprint $table) {
            $table->dropIndex('stock_movements_branch_drug_type_created_index');
        });

        Schema::table('drugs', function (Blueprint $table) {
            $table->dropIndex('drugs_name_ar_index');
            $table->dropIndex('drugs_name_en_index');
        });

        Schema::table('reservations', function (Blueprint $table) {
            $table->dropIndex('reservations_branch_status_index');
        });

        Schema::table('sales', function (Blueprint $table) {
            $table->dropIndex('sales_branch_created_index');
        });

        Schema::table('purchase_invoices', function (Blueprint $table) {
            $table->dropIndex('purchase_invoices_branch_created_index');
        });
    }
};
