# Phases & Tasks — pharmacy_erp MVP (cheaper-LLM ready)

> كل task = عمل واحد، scope واحد، acceptance criterion واحد. لا تدمج. cheaper model يقرأ task 하나 ويتمه.

## Phase 0 — Setup (Week 1 start)
- T0.1 Init Laravel project in back/ (composer create-project laravel/laravel). Acceptance: `php artisan serve` runs.
- T0.2 Init Flutter project in front/ (flutter create). Acceptance: `flutter run -d windows` runs blank app.
- T0.3 .env + MySQL DB created (pharmacy_erp). Acceptance: migration table exists.
- T0.4 Git init + .gitignore (.env, vendor/, build/). Acceptance: git status clean.

## Phase 1 — Contract & Schema (Week 1)
- T1.1 Write back/docs/openapi.yaml for public endpoints (drugs, pharmacies, availability/changes, reservations). Acceptance: file valid YAML, all endpoints have request/response examples.
- T1.2 ERD diagram (docs/ERD.md or image). Acceptance: all tables listed in PLAN §6 present.
- T1.3 Migration: pharmacies, users (with role enum owner/pharmacist/cashier), pharmacy_id FK.
- T1.4 Migration: drugs (name_ar, name_en, active_ingredient, form, strength, price decimal, barcodes json, deleted bool).
- T1.5 Migration: suppliers, purchase_invoices, purchase_items.
- T1.6 Migration: stock_batches (pharmacy_id, drug_id, batch_no, expiry_date, qty), stock_movements (type, qty_change, ref, created_at).
- T1.7 Migration: sales, sale_items (FK stock_batch).
- T1.8 Migration: availability_state (pharmacy_id, drug_id, status, price, updated_at) + unique index.
- T1.9 Migration: api_clients (key, consumer_name, rate_limit), reservations.
- T1.10 Seeders: 3 pharmacies, 300 drugs (real names), demo users.
- T1.11 Global Scope trait for pharmacy_id on all operational models. Acceptance: test cross-tenant returns empty.

## Phase 2 — Auth & Multi-tenant (Week 1-2)
- T2.1 Auth controller: register pharmacy+owner, login (sanctum), logout.
- T2.2 Role middleware (owner/pharmacist/cashier).
- T2.3 Tenant middleware sets pharmacy_id from auth user.
- T2.4 Tests: auth flow + tenant isolation.

## Phase 3 — Catalog (Week 2)
- T3.1 Drug CRUD (admin) + search (name_ar/name_en/barcode).
- T3.2 CSV import endpoint (300-500 rows, validation, report errors).
- T3.3 Flutter catalog feature: list/search/detail.
- T3.4 Flutter CSV import UI.

## Phase 4 — Inventory (Week 3)
- T4.1 Batch receive (purchase increases stock via movement).
- T4.2 FEFO service: pick oldest-expiry batch for sale.
- T4.3 Low stock + near-expiry (90 days) queries.
- T4.4 Block sale of expired batches.
- T4.5 Stock adjustment (mandatory reason) creates movement.
- T4.6 availability_state update in same transaction as movement.
- T4.7 Flutter inventory screens (batches, alerts, adjustment).
- T4.8 Tests: FEFO, expiry block, availability_state transition.

## Phase 5 — Purchasing (Week 4)
- T5.1 Supplier CRUD.
- T5.2 Purchase invoice create (items → batches + movements + availability).
- T5.3 Flutter purchasing screens.

## Phase 6 — POS (Week 5)
- T6.1 Sale create: items → FEFO deduct → movements → availability.
- T6.2 Discount calc (server-side), total verify.
- T6.3 Return sale (reverse movements).
- T6.4 Receipt PDF (80mm) endpoint.
- T6.5 Flutter POS: search/barcode field always focused, cart, discount, pay, receipt print.
- T6.6 Keyboard shortcuts (F2 search, F9 pay).
- T6.7 Tests: POS calc, FEFO deduct, return.

## Phase 7 — Reports (Week 6)
- T7.1 Sales today/month.
- T7.2 Low stock report.
- T7.3 Near-expiry report.
- T7.4 Top selling items.
- T7.5 Item movement history.
- T7.6 Flutter reports screens.

## Phase 8 — Publishing & Public API (Week 6)
- T8.1 Toggle publish pharmacy.
- T8.2 Public API: GET /drugs (cursor pagination).
- T8.3 Public API: GET /pharmacies (cursor).
- T8.4 Public API: GET /availability/changes (cursor, has_more, deleted/is_published).
- T8.5 API key middleware + rate limit.
- T8.6 Cursor encoding/decoding (updated_at, id) opaque.
- T8.7 Idempotency (same page twice safe).
- T8.8 Tests: cursor pagination, idempotency, no quantities leaked.

## Phase 9 — Reservations (Should, Week 7)
- T9.1 POST /reservations (public).
- T9.2 GET /reservations/{id}.
- T9.3 Pharmacist accept/reject UI + stock reserve on accept (2h expiry).
- T9.4 Expiry job.

## Phase 10 — Integration & Demo (Week 8)
- T10.1 Integration with pharmacy_finder (sandbox data).
- T10.2 Demo data seeder (3 pharmacies, 300 drugs, sales history).
- T10.3 Docs: SRS, use cases, Future Work.
- T10.4 Run FINAL_PROMPT → API_HANDOFF.md.
- T10.5 Rehearsal (7-min demo script).

## Rules for cheaper model
1. One task per prompt. Never combine.
2. Read PLAN.md + CLAUDE.md before each task.
3. If unclear, ask; don't guess.
4. Commit after each task with message "T{x.y}: <short>".
5. Run tests for touched module before marking done.
6. Never implement Should/Future without Must green.
