# Part 2: Optimization

This document explains the approach taken to optimize the large `inspections` table with 500k+ records, covering indexing strategies, partitioning, use of materialized views, and query performance analysis with `EXPLAIN` and `EXPLAIN ANALYZE`.

---

## Indexing Strategies

- Composite indexes on `(asset_id, performed_at DESC)` allow quick retrieval of recent inspections per asset with efficient index scans rather than full table scans.
- Partial indexes such as those filtering only `failed` inspections (`status = 'fail'`) reduce index and scan size, improving query speed on failure-related queries.
- Indexes on filtering columns like `status` and `performed_at` optimize time-range and status-filtered queries.
- Work orders are indexed with `(asset_id, created_at DESC)` to efficiently fetch recent work orders.

Proper indexing reduces I/O and CPU cost by narrowing data scans to relevant index entries.

---

## Partitioning

- Range partitioning on the `performed_at` timestamp is recommended to split the large inspection table into monthly or yearly partitions.
- This helps queries by pruning partitions outside the queried date range, significantly reducing scanned data.
- List partitioning by asset type or city district can be used if queries often filter by those columns.

Example partition creation:

CREATE TABLE inspections_y2025m01 PARTITION OF inspectionsFOR VALUES FROM (‘2025-01-01’) TO (‘2025-02-01’);

---

## Materialized Views

- Useful for precomputing expensive aggregations or queries run frequently, such as latest inspections per asset or failed inspection counts per asset.
- Improves performance by caching results and reducing computation at query time.
- Require scheduled manual or trigger-based refreshes to keep data up to date.

Example:

CREATE MATERIALIZED VIEW latest_inspections ASSELECT DISTINCT ON (asset_id) \* FROM inspections ORDER BY asset_id, performed_at DESC;

---

## Query Analysis with EXPLAIN and EXPLAIN ANALYZE

- `EXPLAIN` shows the query planner's estimated execution plan without actual execution. Useful for understanding query strategies.
- `EXPLAIN ANALYZE` executes the query and displays actual execution statistics including runtime, rows processed, and cost estimates.
- These tools help identify slow operations such as full sequential scans on large tables, unindexed joins, or costly sorts.
- Based on output, indexes can be added or queries rewritten for efficiency.

---

## Summary

These strategies—indexes, partitioning, materialized views, and using the PostgreSQL query planner tools—combine to optimize performance and scalability on large datasets like 500k+ inspection records.

---
