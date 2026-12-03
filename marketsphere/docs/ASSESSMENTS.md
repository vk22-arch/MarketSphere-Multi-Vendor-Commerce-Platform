# Assessment evidence matrix

| # | Assessment | Implementation / evidence | Remaining learner evidence |
|---|---|---|---|
| 01 | Storefront & seller UI | Next.js catalog, search, category filter, add-to-cart, checkout; seller entry point | Add authenticated seller/admin dashboards and screenshots |
| 02 | Commerce APIs | Express catalog, onboarding, checkout, orders, returns, admin overview, webhook | Expand promotions/reviews/shipping/settlement CRUD and role-protected admin actions |
| 03 | Database model | PostgreSQL schema for sellers, products, SKUs, carts, orders, ledger, reservations, payments, returns, reviews, promotions, settlements | Add ERD image and reviewed migration history |
| 04 | Security | Helmet, rate limit, Joi validation, parameterized SQL, ownership check on returns, env secrets | Implement production JWT/session RBAC and full resource-level middleware; upload scanning |
| 05 | Pricing/feed | FastAPI deterministic commission/discount and normalized deduplicated feed | Add CSV upload, rule precedence and large-batch streaming tests |
| 06 | Recommendations | FastAPI history-aware endpoint and cold-start explainable fallback | Persist synthetic event dataset and evaluate ranking metrics |
| 07 | Reservation | Transaction + row lock, atomic decrement, expiry timestamp, release on failed payment, stock ledger idempotency key | Add scheduled expiry worker and high-concurrency stress test |
| 08 | Integrations | Sandbox payment webhook, BullMQ notification job | Add real payment/shipping/email/object-storage sandbox credentials and signature verification |
| 09 | Docker | Compose services, internal network, volumes, health checks | Add production secrets/network policies and image scanning |
| 10 | Git collaboration | Suggested branch/PR templates below | Configure repository protections and code owners on GitHub |
| 11 | CI/CD | GitHub Actions tests and build workflow | Add registry, staging deployment secrets, approval and rollback workflow |
| 12 | Test suite | API validation tests; Python pricing/feed/recommendation tests | Add parallel checkout, duplicate webhook, refund and Playwright E2E regression tests |
| 13 | API docs | OpenAPI starter endpoint and docs/API.md | Complete request/response schemas for every extended endpoint |
| 14 | Deployment | Docker-ready multi-service app | Configure domain, TLS, CDN, private managed DB, backups and monitoring |
| 15 | Incident simulation | RCA runbook with reproducible failure patterns | Execute drills and attach logs, SQL evidence, screenshots and regression results |

## Acceptance checklist

- [ ] `docker compose up --build` succeeds from a clean checkout.
- [ ] Product list and search render in browser.
- [ ] A valid checkout creates one order and reserves stock.
- [ ] Two simultaneous requests for the final SKU: exactly one succeeds.
- [ ] Replaying one provider event ID does not apply the event twice.
- [ ] Failed payment releases reserved stock exactly once.
- [ ] Pricing tests and API tests pass.
- [ ] OpenAPI, setup guide, threat notes and RCA are reviewed.
