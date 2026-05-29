# Changelog

## 2026-05-20

- Added `Idempotency-Key` support for `POST /v1/charges`.
- Duplicate charge requests with the same `Idempotency-Key` now return the
  original charge id and must not create a second charge.

