# Operations guide

## Health and shutdown

- API liveness: `GET /health` (checks DB + Redis); readiness: `GET /ready`.
- Python liveness: `GET /health`.
- API handles SIGTERM/SIGINT and closes server, PostgreSQL pool and Redis connection. Worker closes BullMQ worker on SIGTERM.
- Compose persists PostgreSQL and Redis data in named volumes.

## Observability baseline

Every API response has `x-request-id`. Extend JSON logs with request ID, route, status, latency, actor ID (never tokens), order ID and provider event ID. Do not log card data, credentials, access tokens or unnecessary PII. Add Prometheus/OpenTelemetry metrics for checkout success/failure, reservation conflicts, queue depth/age, webhook dedupe, payment/order mismatch, DB pool saturation and API latency.

## Backup and recovery

Schedule encrypted `pg_dump` backups, store off-host, define RPO/RTO, and regularly restore into an isolated environment. Redis is rebuildable; PostgreSQL is authoritative. Keep schema migrations versioned and reviewed.

## Deployment checklist

Separate dev/staging/prod; use managed secrets; private DB networking; HTTPS; CDN for static assets; automated migrations; readiness-gated rolling deploy; backup before migration; smoke tests; manual production approval; documented rollback.
