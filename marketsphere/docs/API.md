# API reference (v1)

Base URL: `http://localhost:4000/api/v1`. JSON request/response bodies. Errors: `{ "error": { "code": "...", "message": "...", "requestId": "..." } }`.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/products?q=&category=&page=1&limit=20` | Search/filter catalog with pagination |
| POST | `/sellers` | Submit seller onboarding (`id`, `name`, `email`) |
| POST | `/cart/checkout` | Create order + reservations (`customerId`, `items[{skuId,quantity}]`) |
| GET | `/orders/:id` | Fetch order and line items |
| POST | `/webhooks/payment` | Sandbox payment event (`eventId`, `orderId`, `status`) |
| POST | `/returns` | Create return request (`orderId`, `customerId`, `reason`) |
| GET | `/admin/overview` | Demo aggregate dashboard data |

Python service:
- `POST /pricing/quote` — deterministic price, promotion, commission and seller net.
- `POST /feeds/normalize` — normalize/deduplicate feed records.
- `GET /recommendations/{customer_id}?viewed=p1,p2` — explainable recommendations.

Webhook security: the demo endpoint is deliberately a sandbox. Production must verify provider signature against the raw request body, timestamp/replay window and provider account before processing. Persist provider event ID with a unique constraint and process state changes in the same DB transaction.
