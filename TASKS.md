# Task Specifications — pharmacy_erp MVP

> Format لكل task: ID | Title | Depends | Input | Output | Acceptance | Tests.
> cheaper model ينفذ task واحد (أو batch من tasks مستقلة) ثم يوقف ويطلب review.

## Phase 0 — Setup
### T0.1 Init Laravel
- Depends: none
- Input: none
- Output: back/ Laravel project
- Acceptance: `php artisan serve` returns 200 on /
- Tests: none

### T0.2 Init Flutter
- Depends: none
- Output: front/ Flutter project
- Acceptance: `flutter run -d windows` launches

### T0.3 DB + .env
- Depends: T0.1
- Output: MySQL db pharmacy_erp, .env configured
- Acceptance: `php artisan migrate` runs (empty)

### T0.4 Git init
- Depends: none
- Output: .gitignore, initial commit
- Acceptance: git status clean

## Phase 1 — Contract & Schema
### T1.1 OpenAPI public endpoints
- Depends: T0.1
- Output: back/docs/openapi.yaml
- Acceptance: valid YAML; paths /drugs /pharmacies /availability/changes /reservations with examples
- Tests: lint openapi (if tool available)

### T1.2 ERD
- Depends: none
- Output: docs/ERD.md
- Acceptance: all tables in PLAN §6 listed with columns

### T1.3..T1.9 Migrations (one per task)
- T1.3 pharmacies + users(role enum) + pharmacy_id FK
- T1.4 drugs
- T1.5 suppliers + purchase_invoices + purchase_items
- T1.6 stock_batches + stock_movements
- T1.7 sales + sale_items
- T1.8 availability_state + unique index
- T1.9 api_clients + reservations
- Each: Depends previous migration; Acceptance: migrate + rollback works; Tests: migration test (optional)

### T1.10 Seeders demo data
- Depends: T1.3..T1.9
- Output: 3 pharmacies, 300 drugs, demo users
- Acceptance: `php artisan db:seed` completes; counts verified

### T1.11 Global Scope trait
- Depends: T1.3
- Output: trait BelongsToPharmacy applied to operational models
- Acceptance: cross-tenant query returns empty
- Tests: TenantIsolationTest

## Phase 2 — Auth
### T2.1 Auth endpoints
- Depends: T1.3, T1.11
- Output: register/login/logout (sanctum)
- Acceptance: postman flow works
- Tests: AuthTest

### T2.2 Role middleware
- Depends: T2.1
- Output: middleware checks role
- Acceptance: cashier gets 403 on admin route
- Tests: RoleTest

### T2.3 Tenant middleware
- Depends: T2.1
- Output: sets pharmacy context
- Acceptance: auth user's pharmacy_id available
- Tests: included in TenantIsolationTest

## Phase 3 — Catalog
### T3.1 Drug CRUD + search
- Depends: T1.4, T2.1
- Output: controllers + requests + resources
- Acceptance: CRUD + search by name/barcode
- Tests: DrugCrudTest

### T3.2 CSV import
- Depends: T3.1
- Output: endpoint + validation + error report
- Acceptance: import 300 rows; bad rows reported
- Tests: CsvImportTest

### T3.3 Flutter catalog
- Depends: T3.1
- Output: feature catalog (data/providers/ui)
- Acceptance: list/search/detail renders RTL

### T3.4 Flutter CSV import UI
- Depends: T3.2, T3.3
- Output: upload + progress + errors

## Phase 4 — Inventory
### T4.1 Batch receive
- Depends: T1.6, T3.1
- Output: service creates batch + movement
- Acceptance: qty increases; movement row exists
- Tests: ReceiveTest

### T4.2 FEFO service
- Depends: T4.1
- Output: FefoService::pick(drug, qty) returns batch(es)
- Acceptance: oldest expiry first
- Tests: FefoTest

### T4.3 Low stock + near-expiry queries
- Depends: T4.1
- Output: query scopes
- Acceptance: returns correct sets
- Tests: InventoryQueryTest

### T4.4 Block expired sale
- Depends: T4.2
- Output: validation in sale service
- Acceptance: selling expired batch throws
- Tests: ExpiredBlockTest

### T4.5 Stock adjustment
- Depends: T4.1
- Output: endpoint with mandatory reason
- Acceptance: movement type=adjust
- Tests: AdjustTest

### T4.6 availability_state update in transaction
- Depends: T4.1
- Output: service updates state on movement
- Acceptance: state matches computed
- Tests: AvailabilityStateTest

### T4.7 Flutter inventory screens
- Depends: T4.1..T4.6
- Output: batches, alerts, adjustment UI

### T4.8 Tests bundle
- Depends: T4.1..T4.6
- Output: all inventory tests green

## Phase 5 — Purchasing
### T5.1 Supplier CRUD
- Depends: T1.5, T2.1
### T5.2 Purchase invoice create
- Depends: T5.1, T4.1
- Output: creates batches+movements+availability in transaction
- Tests: PurchaseInvoiceTest
### T5.3 Flutter purchasing
- Depends: T5.2

## Phase 6 — POS
### T6.1 Sale create (FEFO deduct)
- Depends: T4.2, T4.4
- Tests: SaleCreateTest
### T6.2 Discount + total (server)
- Depends: T6.1
- Tests: PosCalcTest
### T6.3 Return sale
- Depends: T6.1
- Tests: ReturnTest
### T6.4 Receipt PDF 80mm
- Depends: T6.1
### T6.5 Flutter POS UI
- Depends: T6.1..T6.4
### T6.6 Keyboard shortcuts
- Depends: T6.5
### T6.7 Tests bundle
- Depends: T6.1..T6.3

## Phase 7 — Reports
### T7.1..T7.5 Report endpoints (each own task)
- Depends: T6.1
- Tests: ReportTest
### T7.6 Flutter reports
- Depends: T7.1..T7.5

## Phase 8 — Publishing & Public API
### T8.1 Toggle publish
- Depends: T2.1
### T8.2 GET /drugs cursor
- Depends: T1.1, T1.4
- Tests: PublicDrugsTest
### T8.3 GET /pharmacies cursor
- Depends: T8.1
- Tests: PublicPharmaciesTest
### T8.4 GET /availability/changes cursor
- Depends: T4.6
- Tests: FeedTest (cursor, has_more, idempotency, deleted)
### T8.5 API key middleware + rate limit
- Depends: T1.9
### T8.6 Cursor encode/decode
- Depends: T8.2
### T8.7 Idempotency
- Depends: T8.2, T8.4
### T8.8 Tests bundle (no quantities leaked)
- Depends: T8.2..T8.7

## Phase 9 — Reservations (Should)
### T9.1 POST /reservations (public)
### T9.2 GET /reservations/{id}
### T9.3 Pharmacist accept/reject + reserve stock (2h)
### T9.4 Expiry job

## Phase 10 — Integration & Demo
### T10.1 Integration with pharmacy_finder (sandbox)
### T10.2 Demo data seeder
### T10.3 Docs (SRS, use cases, Future Work)
### T10.4 Run FINAL_PROMPT → API_HANDOFF.md
### T10.5 Rehearsal 7-min demo

## Execution gates
- Gate A (after Phase 1): review migrations + invariants consistency.
- Gate B (after Phase 4): FEFO + availability tests green.
- Gate C (after Phase 8): public API tests + no quantity leak.
- Gate D (after Phase 10): full demo rehearsal.

## Cheaper-LLM rules
1. One task per prompt. Never combine.
2. Read PLAN.md, CLAUDE.md, docs/* before each task.
3. If unclear or conflicts with PLAN, ask; don't guess.
4. Commit after each task: "T{x.y}: <short>".
5. Run tests for touched module before done.
6. Never implement Should/Future before Must green.
7. Do not modify files outside task scope.
