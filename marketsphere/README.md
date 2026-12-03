# MarketSphere — Multi-Vendor Commerce Platform

Assessment-oriented, locally runnable reference implementation. It includes a Next.js storefront, Express commerce API, FastAPI pricing/recommendation service, PostgreSQL, Redis/BullMQ worker, Docker Compose, tests, API docs and operational runbooks.

> **Scope and safety:** This is a working educational MVP, not a certified production marketplace. Payment/shipping integrations are deterministic sandbox adapters; configure real providers, secrets, legal/tax rules, email and object storage before production. Admin/seller demo identities are seeded for local assessment only. Do not expose demo credentials publicly.

## Quick start

Requirements: Docker Desktop (or Docker Engine + Compose), Git. From this directory:

```bash
cp .env.example .env
docker compose up --build
```

Open:
- Storefront: http://localhost:3000
- Express API / Swagger: http://localhost:4000/health and http://localhost:4000/docs
- FastAPI docs: http://localhost:8000/docs
- PostgreSQL: localhost:5432 (database `marketsphere`)

Seeded catalog is loaded automatically. Try `GET http://localhost:4000/api/v1/products`, then `POST /api/v1/cart/checkout` with `{ "customerId":"customer-demo", "items":[{"skuId":"sku-mug","quantity":1}] }`.

## Local development without Docker

Run PostgreSQL and Redis, then:

```bash
cd services/api && npm install && npm run dev
cd services/python && pip install -r requirements.txt && uvicorn app.main:app --reload --port 8000
cd apps/web && npm install && npm run dev
```

## Architecture

- `apps/web`: Next.js App Router UI. UI calls the Express API; it does not own business rules.
- `services/api`: authoritative commerce API, PostgreSQL transactions, RBAC middleware, inventory reservation, idempotent webhook, BullMQ worker.
- `services/python`: bounded deterministic pricing/feed/recommendation functions. It does not own authoritative order or inventory data.
- PostgreSQL is the system of record. Redis is cache/queue only.

## Core demo flows

1. Browse/search/filter products.
2. Add SKU/quantity to cart and checkout.
3. Checkout reserves stock atomically in a DB transaction using `SELECT ... FOR UPDATE`; simultaneous buyers cannot both reserve the final unit.
4. Orders have explicit state transitions; stock movements are recorded.
5. Payment webhook events are deduplicated by provider event ID.
6. Return/refund and seller/catalog endpoints are exposed as documented API routes; payment/shipping are sandbox adapters.

## Tests

```bash
cd services/api && npm test
cd services/python && pip install -r requirements.txt && pytest
```

The API test suite expects PostgreSQL and Redis from Compose. Add browser E2E tests using Playwright in `apps/web` before external evaluation.

## Demo API

- `GET /api/v1/products?q=mug&category=Home&page=1&limit=20`
- `POST /api/v1/sellers` — seller onboarding
- `POST /api/v1/cart/checkout` — customer checkout
- `POST /api/v1/webhooks/payment` — idempotent payment event
- `POST /api/v1/returns` — request return
- `GET /api/v1/orders/:id` — order detail
- `GET /api/v1/admin/overview` — admin dashboard summary

All endpoints use JSON. Errors have `{ error: { code, message, requestId } }` shape. Pagination uses `page`, `limit`, `total`.

## Assessment map

See [`docs/ASSESSMENTS.md`](docs/ASSESSMENTS.md), [`docs/API.md`](docs/API.md), [`docs/SECURITY.md`](docs/SECURITY.md), [`docs/OPERATIONS.md`](docs/OPERATIONS.md), and [`docs/RCA-RUNBOOK.md`](docs/RCA-RUNBOOK.md). Assessment 08 integrations are sandbox adapters; Assessment 11 includes CI checks but staging/production credentials and environments must be supplied by the learner.

## Environment

See `.env.example`. Never commit `.env`; rotate all secrets before deployment. `docker-compose.yml` uses local-only demo settings.
