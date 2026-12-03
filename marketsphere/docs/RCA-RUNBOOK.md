# Incident simulation and RCA runbook

For every drill record: UTC timestamp, impact, detection, timeline, request IDs, affected order/SKU/provider IDs, SQL snapshots, root cause, correction, regression test and recurrence prevention.

## Overselling / stale stock

1. Reproduce with two concurrent checkout calls for a SKU whose stock is 1.
2. Inspect `skus.stock`, `reservations`, `stock_ledger`, order rows and request IDs.
3. Confirm checkout locks the SKU row with `FOR UPDATE`, validates stock and decrements inside one transaction.
4. Regression: launch N parallel requests; assert one success, N-1 insufficient-stock conflicts, stock never negative, and one reservation/ledger movement.

## Payment/order mismatch or duplicate callback

1. Replay the same provider event ID twice and compare `webhook_events`, `payments`, `orders`.
2. Verify the unique event ID constraint and event insertion + order transition are one transaction.
3. For production, verify signature, provider payment amount/currency/order reference and reconciliation before marking paid.

## Failed shipping callback

1. Inspect provider callback ID, queue attempts, dead-letter/failed job record and shipment state.
2. Retry only idempotent operations; reconcile provider state before manual repair.

## Slow search

1. Capture query plan with `EXPLAIN (ANALYZE, BUFFERS)`.
2. Check pagination, indexes, N+1 query count and pool saturation.
3. Add appropriate trigram/full-text index only after measuring; compare p95 latency.

## Duplicate refund

1. Compare refund provider IDs, order state and refund ledger.
2. Enforce unique idempotency key per refund request and transactional state transition.
3. Reconcile provider refund amount against captured amount; never blindly retry an ambiguous timeout.
