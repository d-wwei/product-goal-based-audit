# Idempotency Test Notes

Scenario:

1. Send `POST /v1/charges` with `Idempotency-Key: order-123`.
2. Repeat the same request with the same key.
3. Assert exactly one charge is created.
4. Assert the second response returns the original charge id.

