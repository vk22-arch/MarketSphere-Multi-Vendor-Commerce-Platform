# Security design and production hardening

## Trust boundaries

Browser → Next.js UI → Express API → PostgreSQL. Express calls Python only for bounded computation. Redis carries jobs/cache, never authoritative order state. External payment/shipping providers call signed webhook endpoints.

## Included controls

- Helmet security headers, request size cap, rate limiting and request correlation ID.
- Joi server-side request validation; parameterized SQL queries.
- PostgreSQL constraints and transactional checkout; row-level lock protects SKU stock.
- Return creation checks order ownership and eligible order state.
- Secrets read from environment; `.env` excluded from source control.

## Required before production

1. Replace demo identity with verified login, short-lived access tokens or secure server sessions, refresh rotation/revocation and MFA for privileged roles.
2. Add RBAC middleware for customer, seller, warehouse, support and admin; enforce seller ownership on every seller resource and customer ownership on every order read/write.
3. Verify webhook signatures using raw bytes, timestamp tolerance and constant-time comparison; add provider event deduplication and reconciliation.
4. Validate MIME/content, scan uploads, use private object storage and short-lived signed URLs.
5. Add CSRF protection for cookie auth, strict CORS allowlist, TLS, secure cookies, password hashing and account lockout.
6. Add audit logs for admin actions, PII minimization/retention, encryption at rest and tested restore procedures.
7. Add dependency/container scanning, SAST, secret scanning, least-privilege DB users and network policy.

Demo credentials and seed records are synthetic and must not be used in a public deployment.
