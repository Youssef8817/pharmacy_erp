# API Contract — pharmacy_erp (public)

> Source of truth: `back/docs/openapi.yaml` (v1.1.0). This doc summarizes PLAN.md §5.

## Base
- Base URL: `/api/public/v1`
- Header: `X-API-Key` (per consumer, issued by admin)
- Rate limit per key. HTTPS only.

## Endpoints
| Method | Path | Purpose |
|---|---|---|
| GET | /drugs?cursor= | Catalog snapshot then delta |
| GET | /pharmacies?cursor= | Published pharmacies (incl unpublish) |
| GET | /availability/changes?cursor=&limit=500 | Availability feed |
| POST | /reservations (Should) | Create reservation |
| GET | /reservations/{id} (Should) | Reservation status |

## Sync rules
- No cursor = full snapshot of current rows (paginated). Returns next_cursor.
- Order by (updated_at, id). cursor opaque (base64).
- Delete/unpublish = deleted:true or is_published:false in feed (never removed). Deleted/soft-deleted drugs stay in the feed with deleted:true.
- Availability delta = rows whose status OR price changed since the cursor; each row carries branch_id and is_published.
- has_more:true → continue immediately (no 60s wait). Also stop on an empty page / null next_cursor.
- Idempotent: same page twice = same result.

## Availability statuses
- in_stock: qty >= threshold (default 10)
- low: 1..threshold-1
- out: 0
- Computed from valid batches only.
- Feed row written when status or price changes.

## Security
- No quantities, no cost, no sales/customer data. Status only.
- Public reservation responses never contain patient PII (patient_name, phone, external_ref).
- Stale: last_activity_at older than 48h.

## Reservation (Should)
- POST {pharmacy_id OR branch_id, drug_id, qty, patient_name?, phone?, external_ref?} — pharmacy_id resolves to its published branch server-side; authenticated by the consumer ApiClient key only.
- States: pending → accepted | rejected | expired
- Stock reserved on accept only; expires after 2h; accepted reservations get a 2h pickup deadline.
