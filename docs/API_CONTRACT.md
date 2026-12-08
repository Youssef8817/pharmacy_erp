# API Contract — pharmacy_erp (public)

> Source of truth: `back/docs/openapi.yaml` (to be written in T1.1). This doc summarizes PLAN.md §5.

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
- No cursor = full snapshot (paginated). Returns next_cursor.
- Order by (updated_at, id). cursor opaque (base64).
- Delete/unpublish = deleted:true or is_published:false in feed (never removed).
- has_more:true → continue immediately (no 60s wait).
- Idempotent: same page twice = same result.

## Availability statuses
- in_stock: qty > threshold
- low: 1..threshold
- out: 0
- Computed from valid batches only.
- Feed row written only when status changes.

## Security
- No quantities, no cost, no sales/customer data. Status only.
- Stale: last_activity_at older than 48h.

## Reservation (Should)
- POST {pharmacy_id, drug_id, qty, patient_name, phone}
- States: pending → accepted | rejected | expired
- Stock reserved on accept only; expires after 2h.
