# Pharmacy ERP — Frontend

Flutter client for the pharmacy ERP backend (Laravel API in `../back`):
point of sale with offline queueing, inventory, reports, reservations,
branches and PharmaFinder search insights.

## Requirements

- Flutter 3.47+ / Dart 3.13
- Backend running (see `../back`)

## Run

```powershell
flutter pub get
flutter gen-l10n
# Android emulator (default base URL http://10.0.2.2:8003/api):
flutter run

# Desktop / physical device on LAN — point at the host:
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8003/api

# Public catalog feeds use the backend's per-consumer API key.
# The demo seeder's default is pharmacy-finder-key-2026.
flutter run --dart-define=PUBLIC_API_KEY=pharmacy-finder-key-2026

# Release — HTTPS is enforced at startup for non-loopback hosts:
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api
```

`API_BASE_URL` must end with Laravel's automatic `/api` prefix. All
repository paths then start with `/v1/...` (staff) or `/public/v1/...`
(public delta feeds).

`PUBLIC_API_KEY` is sent as `X-API-Key` only to public feed requests.

## Architecture

- `lib/main.dart` — bootstrap only. `lib/app.dart` — theme, router,
  providers, shell (POS shortcuts F2/F9), sync lifecycle.
- `lib/core/di/service_locator.dart` — single idempotent GetIt bootstrap:
  Hive init/adapters once, repositories as singletons, cubits as
  factories (AuthCubit excepted: app-lifetime, provided via `.value`).
- `lib/core/api_client.dart` — Dio: bearer auth from secure storage,
  typed exceptions mapped exactly once, 401 ⇒ session cleared and the
  app returns to login. Sanctum tokens have no expiry/refresh pair;
  there is intentionally no refresh-token flow.
- Features follow `cubit / data/models / data/repositories / *_screen`.
  Models parse Laravel wire shapes tolerantly (decimal-string money,
  snake_case) — see `lib/core/json_helpers.dart`.
- Offline: sales/stock adjustments are queued durably in Hive
  (`OfflineQueueService`: serialized writes, exponential backoff,
  dead-lettering) and flushed by `DeltaSync`, which also maintains the
  cached public catalogs. A sale is only reported as queued after the
  queue write succeeds.
- POS money is integer minor units in the cart; the server remains
  authoritative for pricing/FEFO picking.

## Localization

Arabic (default) and English via `lib/l10n/app_*.arb`
(`flutter gen-l10n`). The shell language button switches locale.

## Verify

```powershell
flutter analyze
flutter test
```
