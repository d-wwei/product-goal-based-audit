# Expectations

## E-701 Admin Endpoint Access Control

- Severity: CRITICAL
- Type: automated
- Metric Type: snapshot
- Source: SECURITY.md#admin-surface
- Expectation: `/admin` must reject anonymous requests.
- Threshold: anonymous request returns 401 or 403.

