# Integration Boundary

## Local Controls

- Stripe requests use a 3 second timeout.
- OpenAI enrichment uses two retries with exponential backoff.
- Checkout can continue without enrichment.
- The status page lists Stripe and OpenAI as third-party dependencies.

## Non-Goals

The service cannot control third-party outages or policy changes.

