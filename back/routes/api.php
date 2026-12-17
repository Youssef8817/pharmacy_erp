<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\BranchController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\DrugController;
use App\Http\Controllers\ExpenseController;
use App\Http\Controllers\FinancialController;
use App\Http\Controllers\PharmacyController;
use App\Http\Controllers\PharmaFinderController;
use App\Http\Controllers\PublicController;
use App\Http\Controllers\PurchaseController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\ReservationController;
use App\Http\Controllers\ReturnController;
use App\Http\Controllers\SaleController;
use App\Http\Controllers\SettingsController;
use App\Http\Controllers\ShiftController;
use App\Http\Controllers\StockController;
use App\Http\Controllers\StocktakeController;
use App\Http\Controllers\SupplierController;
use App\Http\Controllers\SupplierPaymentController;
use App\Http\Controllers\UserAdminController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::middleware('throttle:5,1')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
    });

    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/me', [AuthController::class, 'me']);
        Route::post('/refresh', [AuthController::class, 'refresh']);

        // ---- Workspace: dashboard + owner (Level 1) ----
        Route::middleware('permission:dashboard')->group(function () {
            Route::get('dashboard', [DashboardController::class, 'index']);
        });
        Route::get('owner/workspace', [DashboardController::class, 'ownerWorkspace']);

        // ---- Pharmacies (Owner -> Pharmacies; employees read their own) ----
        Route::apiResource('pharmacies', PharmacyController::class);

        // ---- Products & central catalog ----
        // Read is open to all staff (POS search/barcode); writes need products permission.
        Route::get('drugs', [DrugController::class, 'index']);
        Route::get('drugs/central-catalog', [DrugController::class, 'centralCatalog'])->middleware('permission:products');
        Route::get('drugs/export', [DrugController::class, 'export'])->middleware('permission:products');
        Route::post('drugs/import', [DrugController::class, 'import'])->middleware('permission:products');
        Route::get('drugs/{drug}', [DrugController::class, 'show']);
        Route::middleware('permission:products')->group(function () {
            Route::post('drugs', [DrugController::class, 'store']);
            Route::put('drugs/{drug}', [DrugController::class, 'update']);
            Route::patch('drugs/{drug}', [DrugController::class, 'update']);
            Route::delete('drugs/{drug}', [DrugController::class, 'destroy']);
        });

        // ---- Inventory ----
        Route::get('stock/overview', [StockController::class, 'overview'])->middleware('permission:inventory');
        Route::get('stock/batches', [StockController::class, 'batches'])->middleware('permission:inventory');
        Route::get('stock/batches/{batch}', [StockController::class, 'batchShow'])->middleware('permission:inventory');
        Route::get('stock/movements', [StockController::class, 'movements'])->middleware('permission:inventory');
        Route::get('stock/drug/{drug}', [StockController::class, 'drugStock'])->middleware('permission:inventory');
        Route::get('stock/fefo/{drug}', [StockController::class, 'fefo']);
        Route::get('stock/low', [StockController::class, 'lowStock']);
        Route::get('stock/near-expiry', [StockController::class, 'nearExpiry']);

        // ---- Suppliers & payments ----
        Route::middleware('permission:suppliers')->group(function () {
            Route::get('suppliers/{supplier}/statement', [SupplierController::class, 'statement']);
            Route::apiResource('suppliers', SupplierController::class);
            Route::apiResource('supplier-payments', SupplierPaymentController::class)->only(['index', 'store']);
        });

        // ---- Purchases ----
        Route::middleware('permission:purchases')->group(function () {
            Route::get('purchases', [PurchaseController::class, 'index']);
            Route::get('purchases/{purchase}', [PurchaseController::class, 'show']);
            Route::post('purchases', [PurchaseController::class, 'store']);
        });

        // ---- POS & sales log ----
        Route::middleware('permission:pos')->group(function () {
            Route::get('sales', [SaleController::class, 'index']);
            Route::get('sales/{sale}', [SaleController::class, 'show']);
            Route::post('sales', [SaleController::class, 'store']);
            Route::post('sales/{id}/return', [SaleController::class, 'returnSale']);
        });

        // ---- Returns ----
        Route::middleware('permission:returns')->group(function () {
            Route::get('returns/customer', [ReturnController::class, 'customerIndex']);
            Route::post('returns/customer', [ReturnController::class, 'customerStore']);
            Route::get('returns/customer/{return}', [ReturnController::class, 'customerShow']);
            Route::get('returns/supplier', [ReturnController::class, 'supplierIndex']);
            Route::post('returns/supplier', [ReturnController::class, 'supplierStore']);
        });

        // ---- Stocktaking ----
        Route::middleware('permission:stocktaking')->group(function () {
            Route::apiResource('stocktakes', StocktakeController::class)->only(['index', 'store', 'show']);
            Route::post('stocktakes/{stocktake}/record', [StocktakeController::class, 'record']);
            Route::post('stocktakes/{stocktake}/approve', [StocktakeController::class, 'approve']);
            Route::post('stocktakes/{stocktake}/cancel', [StocktakeController::class, 'cancel']);
        });

        // ---- Cashbox & shifts ----
        Route::middleware('permission:cashbox')->group(function () {
            Route::get('cashbox', [ShiftController::class, 'cashbox']);
            Route::post('cashbox/manual-movement', [ShiftController::class, 'manualMovement']);
            Route::get('shifts/current', [ShiftController::class, 'current']);
            Route::post('shifts/open', [ShiftController::class, 'open']);
            Route::get('shifts', [ShiftController::class, 'index']);
            Route::get('shifts/{shift}', [ShiftController::class, 'show']);
            Route::post('shifts/{shift}/close', [ShiftController::class, 'close']);
        });

        // ---- Financials ----
        Route::middleware('permission:financials')->group(function () {
            Route::apiResource('expenses', ExpenseController::class)->only(['index', 'store', 'show', 'update']);
            Route::get('financials/summary', [FinancialController::class, 'summary']);
            Route::get('financials/statement', [FinancialController::class, 'statement']);
            Route::get('financials/profit', [FinancialController::class, 'profit']);
        });

        // ---- Reports (legacy + v2) ----
        Route::get('reports/sales-today', [ReportController::class, 'salesToday']);
        Route::get('reports/sales-month', [ReportController::class, 'salesMonth']);
        Route::get('reports/low-stock', [ReportController::class, 'lowStock']);
        Route::get('reports/near-expiry', [ReportController::class, 'nearExpiry']);
        Route::get('reports/top-selling', [ReportController::class, 'topSelling']);
        Route::get('reports/item-movement/{drug}', [ReportController::class, 'itemMovement']);
        Route::middleware('permission:reports')->group(function () {
            Route::get('reports/sales', [ReportController::class, 'sales']);
            Route::get('reports/profit', [ReportController::class, 'profit']);
            Route::get('reports/inventory', [ReportController::class, 'inventory']);
            Route::get('reports/expiry', [ReportController::class, 'expiry']);
            Route::get('reports/purchases', [ReportController::class, 'purchases']);
        });

        // ---- Users & settings ----
        Route::apiResource('users', UserAdminController::class)
            ->parameters(['users' => 'user'])
            ->only(['index', 'store', 'update', 'destroy']);
        Route::middleware('permission:settings')->group(function () {
            Route::get('settings', [SettingsController::class, 'show']);
            Route::get('settings/activity-logs', [SettingsController::class, 'activityLogs']);
        });
        // Settings update is owner-only (enforced in controller); pharmacists
        // still need read access above via permission override if granted.
        Route::put('settings', [SettingsController::class, 'update']);
        Route::patch('settings', [SettingsController::class, 'update']);

        Route::get('reservations/{id}', [ReservationController::class, 'show']);
        Route::post('reservations/{id}/accept', [ReservationController::class, 'accept']);
        Route::post('reservations/{id}/reject', [ReservationController::class, 'reject']);

        // Legacy branch management kept for the public-finder integration
        // only — the ERP exposes no branch UI (one location per pharmacy).
        Route::apiResource('branches', BranchController::class);
        Route::post('branches/{id}/generate-api-key', [BranchController::class, 'generateApiKey']);
        Route::get('branches/{id}/sync-status', [PharmaFinderController::class, 'syncStatus']);
        Route::get('search-insights', [PharmaFinderController::class, 'searchInsights']);
        Route::post('onboarding', [PharmaFinderController::class, 'onboard']);

        Route::middleware('role:owner,pharmacist')->group(function () {
            Route::post('stock/receive', [StockController::class, 'receive']);
            Route::post('stock/adjust', [StockController::class, 'adjust']);
            Route::post('publish/toggle', [PublicController::class, 'togglePublish']);
        });
    });
});

Route::middleware('ratelimit')->prefix('public/v1')->group(function () {
    Route::get('drugs', [PublicController::class, 'drugs']);
    Route::get('pharmacies', [PublicController::class, 'pharmacies']);
    Route::get('availability/changes', [PublicController::class, 'availabilityChanges']);
    Route::post('reservations', [PublicController::class, 'createExternalReservation']);
    Route::get('reservations/{id}', [ReservationController::class, 'publicShow']);
});
