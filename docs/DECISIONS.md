# Decisions

- **2026-12-21 — Demo images:** drug and pharmacy photos are real Wikimedia Commons images under free licenses (CC0, public domain, CC BY, CC BY-SA), stored in `back/public/images/` and served by the ERP itself. Drug photos are chosen by dosage form, not per product. The public API returns `image_url` as an absolute URL, and attribution lives in `back/public/images/CREDITS.md`.
- **2026-12-21 — Public reservation cancel:** `POST /api/public/v1/reservations/{id}/cancel` lets the consumer app cancel a pending or accepted reservation (status `cancelled`). If it was accepted, the held stock is returned through `stock_movements` (`reservation_cancelled`) and availability is recomputed in the same transaction, the same way the expire path does it.
