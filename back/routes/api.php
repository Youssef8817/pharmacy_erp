<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\BranchController;
use App\Http\Controllers\DrugController;
use App\Http\Controllers\PharmaFinderController;
use App\Http\Controllers\PublicController;
use App\Http\Controllers\PurchaseController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\ReservationController;
use App\Http\Controllers\SaleController;
use App\Http\Controllers\StockController;
use App\Http\Controllers\SupplierController;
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

        // Owner + Pharmacist + Cashier (all authenticated)
        Route::apiResource('drugs', DrugController::class);
        Route::post('drugs/import', [DrugController::class, 'import']);
        Route::get('stock/fefo/{drug}', [StockController::class, 'fefo']);
        Route::get('stock/low', [StockController::class, 'lowStock']);
        Route::get('stock/near-expiry', [StockController::class, 'nearExpiry']);
        Route::apiResource('suppliers', SupplierController::class);
        Route::post('purchases', [PurchaseController::class, 'store']);
        Route::post('sales', [SaleController::class, 'store']);
        Route::post('sales/{id}/return', [SaleController::class, 'returnSale']);
        Route::get('reports/sales-today', [ReportController::class, 'salesToday']);
        Route::get('reports/sales-month', [ReportController::class, 'salesMonth']);
        Route::get('reports/low-stock', [ReportController::class, 'lowStock']);
        Route::get('reports/near-expiry', [ReportController::class, 'nearExpiry']);
        Route::get('reports/top-selling', [ReportController::class, 'topSelling']);
        Route::get('reports/item-movement/{drug}', [ReportController::class, 'itemMovement']);
        Route::get('reservations/{id}', [ReservationController::class, 'show']);
        Route::post('reservations/{id}/accept', [ReservationController::class, 'accept']);
        Route::post('reservations/{id}/reject', [ReservationController::class, 'reject']);

        // Branch management
        Route::apiResource('branches', BranchController::class);
        Route::post('branches/{id}/generate-api-key', [BranchController::class, 'generateApiKey']);

        // PharmaFinder endpoints
        Route::get('branches/{id}/sync-status', [PharmaFinderController::class, 'syncStatus']);
        Route::get('search-insights', [PharmaFinderController::class, 'searchInsights']);

        // Pharmacy Onboarding
        Route::post('onboarding', [PharmaFinderController::class, 'onboard']);

        // Owner + Pharmacist only (no cashier)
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
