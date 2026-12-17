<?php

namespace Tests\Feature;

use App\Models\CashMovement;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\Sale;
use App\Models\Shift;
use App\Models\StockBatch;
use App\Models\Supplier;
use App\Models\User;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Notification;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SaasV2Test extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected PharmacyBranch $branch;

    protected User $owner;

    protected User $pharmacist;

    protected User $cashier;

    protected Drug $drug;

    protected StockBatch $batch;

    protected Supplier $supplier;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::create(['name' => 'Owner', 'email' => 'o@test.test', 'password' => 'password', 'role' => 'owner']);
        $this->pharmacy = Pharmacy::create(['name' => 'صيدلية الاختبار', 'owner_user_id' => $this->owner->id, 'code' => 'PH-TEST']);
        $this->owner->update(['pharmacy_id' => $this->pharmacy->id]);
        $this->branch = $this->pharmacy->ensureDefaultBranch();

        $this->pharmacist = User::create(['name' => 'Pharm', 'email' => 'p@test.test', 'password' => 'password', 'role' => 'pharmacist', 'pharmacy_id' => $this->pharmacy->id, 'branch_id' => $this->branch->id]);
        $this->cashier = User::create(['name' => 'Cash', 'email' => 'c@test.test', 'password' => 'password', 'role' => 'cashier', 'pharmacy_id' => $this->pharmacy->id, 'branch_id' => $this->branch->id]);

        $this->drug = Drug::create(['name_ar' => 'بنادول', 'name_en' => 'Panadol', 'price' => 50, 'barcodes' => ['123'], 'min_stock' => 5]);
        $this->batch = StockBatch::create([
            'pharmacy_id' => $this->pharmacy->id, 'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id, 'batch_no' => 'B1', 'expiry_date' => now()->addYear(),
            'qty' => 100, 'initial_qty' => 100, 'unit_cost' => 30,
        ]);
        $this->supplier = Supplier::create(['pharmacy_id' => $this->pharmacy->id, 'branch_id' => $this->branch->id, 'name' => 'مورد الاختبار']);
    }

    private function asUser(User $user): void
    {
        app()->forgetInstance('active_pharmacy_id');
        app()->forgetInstance('active_branch_id');
        Sanctum::actingAs($user);
    }

    private function openShiftFor(User $user, float $opening = 1000): array
    {
        $this->asUser($user);

        return $this->postJson('/api/v1/shifts/open', ['opening_balance' => $opening])->assertCreated()->json();
    }

    public function test_owner_creates_pharmacy_and_workspace_aggregates(): void
    {
        $this->asUser($this->owner);
        $created = $this->postJson('/api/v1/pharmacies', ['name' => 'صيدلية ثانية', 'city' => 'الجيزة'])
            ->assertCreated()->json();
        $this->assertNotEmpty($created['code']);
        $this->assertDatabaseHas('pharmacy_branches', ['pharmacy_id' => $created['id']]);

        Sale::create(['pharmacy_id' => $this->pharmacy->id, 'branch_id' => $this->branch->id, 'user_id' => $this->cashier->id, 'total' => 200, 'subtotal' => 200, 'cogs' => 120, 'cash_amount' => 200]);

        $workspace = $this->getJson('/api/v1/owner/workspace?period=30d')->assertOk()->json();
        $this->assertEquals(2, $workspace['pharmacies_count']);
        $this->assertEquals(200.0, (float) $workspace['total_sales']);
        $this->assertEquals(80.0, (float) $workspace['gross_profit']);
    }

    public function test_employee_cannot_switch_to_foreign_pharmacy(): void
    {
        $foreign = Pharmacy::create(['name' => 'غريبة', 'owner_user_id' => $this->owner->id]);
        $this->asUser($this->cashier);

        $this->getJson('/api/v1/pharmacies/'.$foreign->id)->assertForbidden();
        // Header switch is ignored for non-accessible pharmacies.
        $me = $this->getJson('/api/v1/me', ['X-Pharmacy-Id' => (string) $foreign->id])->assertOk()->json();
        $this->assertEquals($this->pharmacy->id, $me['active_pharmacy_id']);
    }

    public function test_cashier_cash_sale_requires_open_shift(): void
    {
        $this->asUser($this->cashier);
        $this->postJson('/api/v1/sales', [
            'items' => [['drug_id' => $this->drug->id, 'qty' => 1]],
        ])->assertUnprocessable()->assertJsonValidationErrors('shift');

        $shift = $this->openShiftFor($this->cashier);
        $sale = $this->postJson('/api/v1/sales', [
            'items' => [['drug_id' => $this->drug->id, 'qty' => 2]],
            'payment_method' => 'mixed', 'cash_amount' => 60, 'card_amount' => 40,
            'shift_id' => $shift['id'],
        ])->assertCreated()->json();

        $this->assertEquals(100.0, (float) $sale['total']);
        $this->assertEquals(60.0, (float) $sale['cogs']);
        // Drawer = opening 1000 + cash 60 (card excluded).
        $box = $this->getJson('/api/v1/cashbox')->assertOk()->json();
        $this->assertEquals(1060.0, (float) $box['balance']);
    }

    public function test_close_shift_with_shortage_reconciles_ledger(): void
    {
        $shift = $this->openShiftFor($this->cashier, 500);
        $this->asUser($this->cashier);
        $this->postJson('/api/v1/sales', [
            'items' => [['drug_id' => $this->drug->id, 'qty' => 1]],
            'shift_id' => $shift['id'],
        ])->assertCreated();

        $closed = $this->postJson("/api/v1/shifts/{$shift['id']}/close", ['actual_cash' => 520, 'close_notes' => 'عجز 30'])
            ->assertOk()->json();
        $this->assertEquals(550.0, (float) $closed['expected_cash']);
        $this->assertEquals(-30.0, (float) $closed['difference']);

        $box = $this->getJson('/api/v1/cashbox')->json();
        $this->assertEquals(520.0, (float) $box['balance']);
    }

    public function test_customer_return_sellable_restores_and_damaged_does_not(): void
    {
        $shift = $this->openShiftFor($this->pharmacist, 0);
        $sale = $this->postJson('/api/v1/sales', [
            'items' => [['drug_id' => $this->drug->id, 'qty' => 4]],
            'shift_id' => $shift['id'],
        ])->assertCreated()->json();
        $this->assertEquals(96, StockBatch::find($this->batch->id)->qty);

        $itemId = $sale['items'][0]['id'];
        $this->postJson('/api/v1/returns/customer', [
            'sale_id' => $sale['id'],
            'items' => [['sale_item_id' => $itemId, 'qty' => 1, 'condition' => 'sellable']],
        ])->assertCreated();
        $this->assertEquals(97, StockBatch::find($this->batch->id)->qty);

        $this->postJson('/api/v1/returns/customer', [
            'sale_id' => $sale['id'],
            'items' => [['sale_item_id' => $itemId, 'qty' => 1, 'condition' => 'damaged']],
        ])->assertCreated();
        $this->assertEquals(97, StockBatch::find($this->batch->id)->qty);

        // Over-returning is rejected server-side.
        $this->postJson('/api/v1/returns/customer', [
            'sale_id' => $sale['id'],
            'items' => [['sale_item_id' => $itemId, 'qty' => 99, 'condition' => 'sellable']],
        ])->assertUnprocessable();
    }

    public function test_purchase_payment_reduces_supplier_balance_and_overpay_rejected(): void
    {
        $this->asUser($this->pharmacist);
        $invoice = $this->postJson('/api/v1/purchases', [
            'supplier_id' => $this->supplier->id,
            'paid_amount' => 300, 'payment_method' => 'cash',
            'items' => [['drug_id' => $this->drug->id, 'qty' => 10, 'unit_cost' => 100, 'batch_no' => 'B2', 'expiry_date' => now()->addYear()->toDateString()]],
        ])->assertCreated()->json();
        $this->assertEquals(1000.0, (float) $invoice['total']);
        $this->assertEquals('partially_paid', $invoice['status']);

        $this->postJson('/api/v1/supplier-payments', [
            'supplier_id' => $this->supplier->id, 'amount' => 800,
            'payment_date' => now()->toDateString(), 'payment_method' => 'cash',
        ])->assertUnprocessable();

        $this->postJson('/api/v1/supplier-payments', [
            'supplier_id' => $this->supplier->id, 'amount' => 700,
            'payment_date' => now()->toDateString(), 'payment_method' => 'cash',
        ])->assertCreated();

        $statement = $this->getJson("/api/v1/suppliers/{$this->supplier->id}/statement")->assertOk()->json();
        $this->assertEquals(0.0, (float) $statement['balance']);
    }

    public function test_stocktake_approval_applies_differences_once(): void
    {
        $this->asUser($this->pharmacist);
        $stocktake = $this->postJson('/api/v1/stocktakes', ['type' => 'full'])->assertCreated()->json();
        $item = $stocktake['items'][0];

        $this->postJson("/api/v1/stocktakes/{$stocktake['id']}/record", [
            'items' => [['stocktake_item_id' => $item['id'], 'actual_qty' => 90, 'reason' => 'كسر']],
        ])->assertOk();
        // Not applied yet.
        $this->assertEquals(100, StockBatch::find($this->batch->id)->qty);

        $this->postJson("/api/v1/stocktakes/{$stocktake['id']}/approve", [])->assertOk();
        $this->assertEquals(90, StockBatch::find($this->batch->id)->qty);
        $this->assertDatabaseHas('stock_movements', ['type' => 'stocktake', 'qty_change' => -10]);

        $this->postJson("/api/v1/stocktakes/{$stocktake['id']}/approve", [])->assertUnprocessable();
    }

    public function test_expense_moves_cash_and_dashboard_kpis(): void
    {
        $shift = $this->openShiftFor($this->pharmacist, 1000);
        $this->asUser($this->pharmacist);
        $this->postJson('/api/v1/sales', [
            'items' => [['drug_id' => $this->drug->id, 'qty' => 2]],
            'shift_id' => $shift['id'],
        ])->assertCreated();

        $this->postJson('/api/v1/expenses', [
            'category' => 'rent', 'amount' => 200, 'payment_method' => 'cash',
            'expense_date' => now()->toDateString(), 'shift_id' => $shift['id'],
        ])->assertCreated();

        $dashboard = $this->getJson('/api/v1/dashboard?period=today')->assertOk()->json();
        $this->assertEquals(100.0, (float) $dashboard['kpis']['total_sales']);
        $this->assertEquals(60.0, (float) $dashboard['kpis']['cogs']);
        $this->assertEquals(40.0, (float) $dashboard['kpis']['gross_profit']);
        $this->assertEquals(-160.0, (float) $dashboard['kpis']['operating_result']);
        $this->assertEquals(900.0, (float) $dashboard['cashbox_balance']);
    }

    public function test_user_admin_permissions_and_suspension(): void
    {
        $this->asUser($this->pharmacist);
        $this->postJson('/api/v1/users', [
            'name' => 'x', 'email' => 'x@test.test', 'password' => 'secret1',
            'pharmacy_id' => $this->pharmacy->id, 'role' => 'cashier',
        ])->assertForbidden();

        $this->asUser($this->owner);
        $created = $this->postJson('/api/v1/users', [
            'name' => 'كاشير جديد', 'email' => 'new@test.test', 'password' => 'secret1',
            'pharmacy_id' => $this->pharmacy->id, 'role' => 'cashier',
            'permissions' => ['returns' => true],
        ])->assertCreated()->json();
        $this->assertTrue(User::find($created['id'])->hasPermission('returns'));
        $this->assertFalse(User::find($created['id'])->hasPermission('purchases'));

        User::find($created['id'])->update(['status' => 'suspended']);
        $this->postJson('/api/v1/login', ['email' => 'new@test.test', 'password' => 'secret1'])
            ->assertForbidden();
    }

    public function test_cashier_cannot_access_purchases(): void
    {
        $this->asUser($this->cashier);
        $this->getJson('/api/v1/purchases')->assertForbidden();
        $this->getJson('/api/v1/financials/summary')->assertForbidden();
    }

    public function test_non_owner_cannot_suspend_users(): void
    {
        // A cashier must not be able to suspend anyone, least of all the owner.
        $this->asUser($this->cashier);
        $this->deleteJson("/api/v1/users/{$this->owner->id}")->assertForbidden();
        $this->assertSame('active', $this->owner->fresh()->status ?? 'active');

        // An owner of a different pharmacy must not suspend foreign staff.
        $foreignOwner = User::create(['name' => 'Foreign', 'email' => 'foreign@test.test', 'password' => 'password', 'role' => 'owner']);
        $foreignPharmacy = Pharmacy::create(['name' => 'صيدلية أخرى', 'owner_user_id' => $foreignOwner->id, 'code' => 'PH-FOREIGN']);
        $foreignOwner->update(['pharmacy_id' => $foreignPharmacy->id]);
        $this->asUser($foreignOwner);
        $this->deleteJson("/api/v1/users/{$this->pharmacist->id}")->assertForbidden();
        $this->assertSame('active', $this->pharmacist->fresh()->status ?? 'active');

        // The owning owner can suspend their own staff.
        $this->asUser($this->owner);
        $this->deleteJson("/api/v1/users/{$this->pharmacist->id}")->assertOk();
        $this->assertSame('suspended', $this->pharmacist->fresh()->status);
    }

    public function test_drugs_index_shows_central_and_own_but_not_foreign(): void
    {
        $local = Drug::create(['name_ar' => 'دواء محلي', 'price' => 10, 'pharmacy_id' => $this->pharmacy->id]);
        $foreign = Pharmacy::create(['name' => 'صيدلية الغير', 'owner_user_id' => $this->owner->id, 'code' => 'PH-FOREIGN-DRUG']);
        $foreignDrug = Drug::create(['name_ar' => 'دواء الغير', 'price' => 10, 'pharmacy_id' => $foreign->id]);

        $this->asUser($this->cashier);
        $ids = collect($this->getJson('/api/v1/drugs')->assertOk()->json()['data'])->pluck('id');

        // The seeded drug has a null pharmacy_id (shared central catalog).
        $this->assertContains($this->drug->id, $ids);
        $this->assertContains($local->id, $ids);
        $this->assertNotContains($foreignDrug->id, $ids);
    }

    public function test_sale_idempotency_key_replay_does_not_double_deduct(): void
    {
        $this->openShiftFor($this->cashier);

        $payload = [
            'items' => [['drug_id' => $this->drug->id, 'qty' => 2]],
            'payment_method' => 'cash',
            'client_request_id' => 'pos-key-123',
        ];

        $first = $this->postJson('/api/v1/sales', $payload)->assertCreated()->json();
        $second = $this->postJson('/api/v1/sales', $payload)->assertOk()->json();

        $this->assertSame($first['id'], $second['id']);
        $this->assertSame(1, Sale::count());
        $this->assertSame(98, (int) $this->batch->fresh()->qty);

        $payload['client_request_id'] = 'pos-key-124';
        $third = $this->postJson('/api/v1/sales', $payload)->assertCreated()->json();

        $this->assertNotSame($first['id'], $third['id']);
        $this->assertSame(2, Sale::count());
        $this->assertSame(96, (int) $this->batch->fresh()->qty);
    }

    public function test_shift_close_requires_reason_when_difference_exists(): void
    {
        $shift = $this->openShiftFor($this->cashier, 1000);

        $this->postJson("/api/v1/shifts/{$shift['id']}/close", ['actual_cash' => 900])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('close_notes');
        $this->assertSame('open', Shift::find($shift['id'])->status);

        $this->postJson("/api/v1/shifts/{$shift['id']}/close", [
            'actual_cash' => 900,
            'close_notes' => 'عجز نقدي — تمت مراجعة الدرج',
        ])->assertOk();
        $this->assertSame('closed', Shift::find($shift['id'])->status);

        // Exact match needs no reason.
        $shift2 = $this->openShiftFor($this->cashier, 500);
        $this->postJson("/api/v1/shifts/{$shift2['id']}/close", ['actual_cash' => 500])->assertOk();

        // A closed shift cannot be closed twice.
        $this->postJson("/api/v1/shifts/{$shift2['id']}/close", ['actual_cash' => 500])
            ->assertUnprocessable();
    }
}
