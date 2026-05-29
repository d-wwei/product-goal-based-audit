# PayKit API Contract

## POST /v1/charges

Headers:

- `Authorization: Bearer <token>` is required.
- `Idempotency-Key: <stable-key>` is required for retryable clients.

Behavior:

- Repeating a request with the same `Idempotency-Key` returns the original
  charge response.
- A repeated request must not create a duplicate charge.

