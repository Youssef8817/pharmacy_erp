<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Composite index for FEFO queries: pharmacy_id, drug_id, expiry_date, qty
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'drug_id', 'expiry_date', 'qty'], 'stock_batches_pharmacy_drug_expiry_qty_index');
        });

        // Composite index for availability feed: pharmacy_id, drug_id, status
        Schema::table('availability_state', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'drug_id', 'status'], 'availability_state_pharmacy_drug_status_index');
        });

        // Composite index for stock movements reports: pharmacy_id, drug_id, type, created_at
        Schema::table('stock_movements', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'drug_id', 'type', 'created_at'], 'stock_movements_pharmacy_drug_type_created_index');
        });

        // Index for reservations by pharmacy and status
        Schema::table('reservations', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'status'], 'reservations_pharmacy_status_index');
        });

        // Index for sales reports by pharmacy and created_at
        Schema::table('sales', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'created_at'], 'sales_pharmacy_created_index');
        });

        // Index for purchase invoices by pharmacy and created_at
        Schema::table('purchase_invoices', function (Blueprint $table) {
            $table->index(['pharmacy_id', 'created_at'], 'purchase_invoices_pharmacy_created_index');
        });

        // Index for drugs search by name
        Schema::table('drugs', function (Blueprint $table) {
            $table->index('name_ar', 'drugs_name_ar_index');
            $table->index('name_en', 'drugs_name_en_index');
        });
    }

    public function down(): void
    {
        Schema::table('stock_batches', function (Blueprint $table) {
            $table->dropIndex('stock_batches_pharmacy_drug_expiry_qty_index');
        });

        Schema::table('availability_state', function (Blueprint $table) {
            $table->dropIndex('availability_state_pharmacy_drug_status_index');
        });

        Schema::table('stock_movements', function (Blueprint $table) {
            $table->dropIndex('stock_movements_pharmacy_drug_type_created_index');
        });

        Schema::table('drugs', function (Blueprint $table) {
            $table->dropIndex('drugs_name_ar_index');
            $table->dropIndex('drugs_name_en_index');
        });

        Schema::table('reservations', function (Blueprint $table) {
            $table->dropIndex('reservations_pharmacy_status_index');
        });

        Schema::table('sales', function (Blueprint $table) {
            $table->dropIndex('sales_pharmacy_created_index');
        });

        Schema::table('purchase_invoices', function (Blueprint $table) {
            $table->dropIndex('purchase_invoices_pharmacy_created_index');
        });
    }
};
