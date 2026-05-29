# ADR-001: Health Endpoint

## Decision

`GET /healthz` remains unauthenticated so the load balancer can remove unhealthy
instances without depending on OAuth infrastructure.

## Constraints

- `/healthz` must not return customer data.
- `/healthz` must expose only service liveness.
- Business API endpoints still require OAuth.

