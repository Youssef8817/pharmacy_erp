<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // ---- Pharmacies: operational tenant owned by a SaaS Owner ----
        Schema::table('pharmacies', function (Blueprint $t) {
            $t->foreignId('owner_user_id')->nullable()->after('id')->constrained('users')->nullOnDelete();
            $t->string('code')->nullable()->unique();
            $t->string('trade_name')->nullable();
            $t->string('email')->nullable();
            $t->string('country')->nullable();
            $t->string('governorate')->nullable();
            $t->string('city')->nullable();
            $t->string('tax_id')->nullable();
            $t->string('license_no')->nullable();
            $t->string('currency', 10)->default('EGP');
            $t->string('language', 10)->default('ar');
            $t->string('timezone')->default('Africa/Cairo');
            $t->string('status', 20)->default('active'); // active|suspended
            $t->json('settings')->nullable();
        });

        // ---- Users: phone, status, custom permissions, last login ----
        Schema::table('users', function (Blueprint $t) {
            $t->string('phone')->nullable();
            $t->string('status', 20)->default('active'); // active|suspended
            $t->json('permissions')->nullable();
            $t->timestamp('last_login_at')->nullable();
        });

        // ---- Drugs: central catalog (pharmacy_id null) + local products ----
        Schema::table('drugs', function (Blueprint $t) {
            $t->foreignId('pharmacy_id')->nullable()->after('id')->constrained('pharmacies')->cascadeOnDelete();
            $t->string('category')->nullable();
            $t->string('manufacturer')->nullable();
            $t->string('unit')->nullable()->default('علبة');
            $t->boolean('sell_by_unit')->default(false);
            $t->unsignedInteger('min_stock')->default(5);
            $t->string('image_url')->nullable();
            $t->boolean('is_local')->default(false);
            $t->boolean('is_active')->default(true);
            $t->index(['pharmacy_id', 'is_active']);
        });

        // ---- Stock batches: cost + supplier + production date + reserved ----
        Schema::table('stock_batches', function (Blueprint $t) {
            $t->foreignId('supplier_id')->nullable()->constrained('suppliers')->nullOnDelete();
            $t->date('production_date')->nullable();
            $t->decimal('unit_cost', 12, 2)->default(0);
            $t->unsignedInteger('initial_qty')->default(0);
            $t->unsignedInteger('reserved_qty')->default(0);
        });
        DB::statement('UPDATE stock_batches SET initial_qty = qty');

        // Shifts/cash tables must exist before sales.shift_id FK (sqlite).
        $this->createShiftsAndCash();

        // ---- Sales: subtotal, COGS, payment split, shift link, status ----
        Schema::table('sales', function (Blueprint $t) {
            $t->foreignId('shift_id')->nullable()->constrained('shifts')->nullOnDelete();
            $t->decimal('subtotal', 12, 2)->default(0);
            $t->decimal('cogs', 12, 2)->default(0);
            $t->string('payment_method', 20)->default('cash'); // cash|card|mixed
            $t->decimal('cash_amount', 12, 2)->default(0);
            $t->decimal('card_amount', 12, 2)->default(0);
            $t->string('status', 30)->default('completed'); // completed|partially_returned|returned
        });
        DB::statement('UPDATE sales SET subtotal = total + discount, cash_amount = total');

        Schema::table('sale_items', function (Blueprint $t) {
            $t->decimal('unit_cost', 12, 2)->default(0);
            $t->unsignedInteger('returned_qty')->default(0);
        });

        // ---- Purchases: supplier invoice meta + paid/discount/tax/status ----
        Schema::table('purchase_invoices', function (Blueprint $t) {
            $t->string('invoice_no')->nullable();
            $t->date('invoice_date')->nullable();
            $t->decimal('discount', 12, 2)->default(0);
            $t->decimal('tax_amount', 12, 2)->default(0);
            $t->decimal('paid_amount', 12, 2)->default(0);
            $t->string('payment_method', 20)->nullable(); // cash|card|mixed|credit
            $t->string('status', 20)->default('received'); // received|partially_paid|paid
            $t->text('notes')->nullable();
        });

        Schema::table('purchase_items', function (Blueprint $t) {
            $t->foreignId('stock_batch_id')->nullable()->constrained('stock_batches')->nullOnDelete();
            $t->string('batch_no')->nullable();
            $t->date('expiry_date')->nullable();
            $t->unsignedInteger('returned_qty')->default(0);
        });

        // ---- Suppliers extras ----
        Schema::table('suppliers', function (Blueprint $t) {
            $t->string('tax_id')->nullable();
            $t->string('contact_person')->nullable();
            $t->text('notes')->nullable();
            $t->decimal('opening_balance', 12, 2)->default(0);
            $t->string('status', 20)->default('active');
        });

        // ---- Stock movement ledger enrichment ----
        Schema::table('stock_movements', function (Blueprint $t) {
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->integer('qty_before')->nullable();
            $t->integer('qty_after')->nullable();
            $t->string('reason')->nullable();
        });
    }

    private function createShiftsAndCash(): void
    {
        Schema::create('shifts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $t->decimal('opening_balance', 12, 2)->default(0);
            $t->decimal('cash_sales', 12, 2)->default(0);
            $t->decimal('card_sales', 12, 2)->default(0);
            $t->decimal('refunds', 12, 2)->default(0);
            $t->decimal('expenses_total', 12, 2)->default(0);
            $t->decimal('cash_in', 12, 2)->default(0);
            $t->decimal('cash_out', 12, 2)->default(0);
            $t->decimal('expected_cash', 12, 2)->nullable();
            $t->decimal('actual_cash', 12, 2)->nullable();
            $t->decimal('difference', 12, 2)->nullable();
            $t->string('status', 20)->default('open'); // open|closed
            $t->timestamp('opened_at')->nullable();
            $t->timestamp('closed_at')->nullable();
            $t->text('close_notes')->nullable();
            $t->timestamps();
            $t->index(['pharmacy_id', 'status']);
            $t->index(['user_id', 'status']);
        });

        // One cashbox per pharmacy: movement ledger is the source of truth.
        Schema::create('cash_movements', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('shift_id')->nullable()->constrained('shifts')->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            // sale|expense|supplier_payment|sale_return|manual_in|manual_out|opening|purchase_payment
            $t->string('type', 40);
            $t->string('direction', 10); // in|out
            $t->decimal('amount', 12, 2);
            $t->string('ref_type')->nullable();
            $t->unsignedBigInteger('ref_id')->nullable();
            $t->string('payment_method', 20)->nullable(); // cash|card
            $t->text('notes')->nullable();
            $t->timestamp('occurred_at')->nullable();
            $t->timestamps();
            $t->index(['pharmacy_id', 'occurred_at']);
            $t->index(['shift_id', 'occurred_at']);
        });

        Schema::create('expenses', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('shift_id')->nullable()->constrained('shifts')->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->string('category', 40); // rent|utilities|salaries|maintenance|operations|other
            $t->decimal('amount', 12, 2);
            $t->string('description')->nullable();
            $t->string('payment_method', 20)->default('cash');
            $t->date('expense_date');
            $t->string('attachment_url')->nullable();
            $t->timestamps();
            $t->softDeletes();
            $t->index(['pharmacy_id', 'expense_date']);
        });

        Schema::create('supplier_payments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('shift_id')->nullable()->constrained('shifts')->nullOnDelete();
            $t->foreignId('supplier_id')->constrained('suppliers')->cascadeOnDelete();
            $t->foreignId('purchase_invoice_id')->nullable()->constrained('purchase_invoices')->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->decimal('amount', 12, 2);
            $t->date('payment_date');
            $t->string('payment_method', 20)->default('cash');
            $t->text('notes')->nullable();
            $t->timestamps();
            $t->index(['supplier_id', 'payment_date']);
        });

        Schema::create('sale_returns', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('sale_id')->constrained('sales')->cascadeOnDelete();
            $t->foreignId('shift_id')->nullable()->constrained('shifts')->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->string('reason')->nullable();
            $t->string('refund_method', 20)->default('cash'); // cash|card
            $t->decimal('refund_amount', 12, 2)->default(0);
            $t->decimal('cogs_reversed', 12, 2)->default(0);
            $t->string('status', 20)->default('approved');
            $t->timestamps();
            $t->softDeletes();
        });

        Schema::create('sale_return_items', function (Blueprint $t) {
            $t->id();
            $t->foreignId('sale_return_id')->constrained('sale_returns')->cascadeOnDelete();
            $t->foreignId('sale_item_id')->constrained('sale_items')->cascadeOnDelete();
            $t->foreignId('drug_id')->constrained('drugs')->cascadeOnDelete();
            $t->foreignId('stock_batch_id')->nullable()->constrained('stock_batches')->nullOnDelete();
            $t->unsignedInteger('qty');
            $t->string('condition', 20)->default('sellable'); // sellable|inspect|damaged
            $t->decimal('unit_price', 12, 2)->default(0);
            $t->decimal('unit_cost', 12, 2)->default(0);
            $t->timestamps();
        });

        Schema::create('purchase_returns', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('purchase_invoice_id')->constrained('purchase_invoices')->cascadeOnDelete();
            $t->foreignId('supplier_id')->nullable()->constrained('suppliers')->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->string('reason')->nullable();
            $t->decimal('amount', 12, 2)->default(0);
            $t->string('status', 20)->default('approved');
            $t->timestamps();
            $t->softDeletes();
        });

        Schema::create('purchase_return_items', function (Blueprint $t) {
            $t->id();
            $t->foreignId('purchase_return_id')->constrained('purchase_returns')->cascadeOnDelete();
            $t->foreignId('purchase_item_id')->nullable()->constrained('purchase_items')->nullOnDelete();
            $t->foreignId('drug_id')->constrained('drugs')->cascadeOnDelete();
            $t->foreignId('stock_batch_id')->nullable()->constrained('stock_batches')->nullOnDelete();
            $t->unsignedInteger('qty');
            $t->decimal('unit_cost', 12, 2)->default(0);
            $t->timestamps();
        });

        Schema::create('stocktakes', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('branch_id')->nullable()->constrained('pharmacy_branches')->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->string('type', 20)->default('full'); // full|partial
            $t->string('status', 20)->default('draft'); // draft|reviewed|approved|cancelled
            $t->text('notes')->nullable();
            $t->foreignId('approved_by')->nullable()->constrained('users')->nullOnDelete();
            $t->timestamp('approved_at')->nullable();
            $t->timestamps();
            $t->softDeletes();
        });

        Schema::create('stocktake_items', function (Blueprint $t) {
            $t->id();
            $t->foreignId('stocktake_id')->constrained('stocktakes')->cascadeOnDelete();
            $t->foreignId('drug_id')->constrained('drugs')->cascadeOnDelete();
            $t->foreignId('stock_batch_id')->nullable()->constrained('stock_batches')->nullOnDelete();
            $t->integer('system_qty')->default(0);
            $t->integer('actual_qty')->nullable();
            $t->integer('difference')->nullable();
            $t->decimal('cost_value', 12, 2)->default(0);
            $t->string('reason')->nullable();
            $t->timestamps();
        });

        Schema::create('activity_logs', function (Blueprint $t) {
            $t->id();
            $t->foreignId('pharmacy_id')->nullable()->constrained('pharmacies')->cascadeOnDelete();
            $t->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $t->string('action');
            $t->string('subject_type')->nullable();
            $t->unsignedBigInteger('subject_id')->nullable();
            $t->json('details')->nullable();
            $t->string('ip_address', 45)->nullable();
            $t->timestamps();
            $t->index(['pharmacy_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('activity_logs');
        Schema::dropIfExists('stocktake_items');
        Schema::dropIfExists('stocktakes');
        Schema::dropIfExists('purchase_return_items');
        Schema::dropIfExists('purchase_returns');
        Schema::dropIfExists('sale_return_items');
        Schema::dropIfExists('sale_returns');
        Schema::dropIfExists('supplier_payments');
        Schema::dropIfExists('expenses');
        Schema::dropIfExists('cash_movements');
        Schema::table('sales', function (Blueprint $t) {
            $t->dropConstrainedForeignId('shift_id');
        });
        Schema::dropIfExists('shifts');

        Schema::table('stock_movements', function (Blueprint $t) {
            $t->dropConstrainedForeignId('user_id');
            $t->dropColumn(['qty_before', 'qty_after', 'reason']);
        });
        Schema::table('suppliers', function (Blueprint $t) {
            $t->dropColumn(['tax_id', 'contact_person', 'notes', 'opening_balance', 'status']);
        });
        Schema::table('purchase_items', function (Blueprint $t) {
            $t->dropConstrainedForeignId('stock_batch_id');
            $t->dropColumn(['batch_no', 'expiry_date', 'returned_qty']);
        });
        Schema::table('purchase_invoices', function (Blueprint $t) {
            $t->dropColumn(['invoice_no', 'invoice_date', 'discount', 'tax_amount', 'paid_amount', 'payment_method', 'status', 'notes']);
        });
        Schema::table('sale_items', function (Blueprint $t) {
            $t->dropColumn(['unit_cost', 'returned_qty']);
        });
        Schema::table('sales', function (Blueprint $t) {
            $t->dropColumn(['subtotal', 'cogs', 'payment_method', 'cash_amount', 'card_amount', 'status']);
        });
        Schema::table('stock_batches', function (Blueprint $t) {
            $t->dropConstrainedForeignId('supplier_id');
            $t->dropColumn(['production_date', 'unit_cost', 'initial_qty', 'reserved_qty']);
        });
        Schema::table('drugs', function (Blueprint $t) {
            $t->dropConstrainedForeignId('pharmacy_id');
            $t->dropColumn(['category', 'manufacturer', 'unit', 'sell_by_unit', 'min_stock', 'image_url', 'is_local', 'is_active']);
        });
        Schema::table('users', function (Blueprint $t) {
            $t->dropColumn(['phone', 'status', 'permissions', 'last_login_at']);
        });
        Schema::table('pharmacies', function (Blueprint $t) {
            $t->dropConstrainedForeignId('owner_user_id');
            $t->dropColumn(['code', 'trade_name', 'email', 'country', 'governorate', 'city', 'tax_id', 'license_no', 'currency', 'language', 'timezone', 'status', 'settings']);
        });
    }
};
