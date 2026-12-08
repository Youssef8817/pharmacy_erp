# Architecture & Database Specification — pharmacy_erp

## Stack
- Backend: Laravel 11 + MySQL 8, Sanctum auth, API Resources.
- Frontend: Flutter Windows (Riverpod + go_router + dio), feature-first.
- Public API base: `/api/public/v1`, header `X-API-Key`.

## Layers (backend)
Controller → FormRequest → Service → Repository → Model. Services hold business logic (FEFO, availability). Controllers thin.

## Database tables (from PLAN §6)
pharmacies, users, suppliers, purchase_invoices, purchase_items, drugs, stock_batches, stock_movements, sales, sale_items, availability_state, api_clients, reservations.

Rules:
- Every operational table has `pharmacy_id` FK.
- Money: decimal(12,2).
- stock_movements: type enum (receive, sale, return, adjust), qty_change signed, ref_type, ref_id, created_at.
- availability_state unique (pharmacy_id, drug_id).

## Indexes
- stock_batches: (pharmacy_id, drug_id, expiry_date).
- stock_movements: (pharmacy_id, drug_id, created_at).
- availability_state: (updated_at, pharmacy_id, drug_id) for feed cursor.
- drugs: (name_ar), (name_en), unique barcodes via pivot or json.

## Multi-tenant implementation
Trait `BelongsToPharmacy` adds global scope `where pharmacy_id = auth()->user()->pharmacy_id`. Applied to all operational models.

## Error handling
- 401 unauthenticated, 403 forbidden, 422 validation (field errors), 404 not found, 429 rate limit, 500 server.
- Public API errors: { "message": "...", "errors": {...} }.

## Flutter structure
lib/core (api_client dio, theme, router, errors, utils)
lib/features/{auth,catalog,inventory,purchasing,pos,reports,publishing}/data+providers+ui
UI ← Provider ← Repository ← API. No dio in UI.

## State management (Riverpod)
- Providers per feature; POS calculation in single provider with unit tests.
- Error layer converts dio errors to user messages.

## Conventions
- Arabic RTL from day 1 (flutter_localizations).
- Barcode scanner = keyboard input; POS search field always focused.
- Printing: printing + pdf, 80mm receipt.
- Keyboard shortcuts: Shortcuts+Actions (F2 search, F9 pay).
