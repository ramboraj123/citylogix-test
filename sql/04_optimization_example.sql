-- Example: Creating a range partition for inspections (monthly partition example)
CREATE TABLE inspections_2025_09 PARTITION OF inspections
FOR VALUES FROM ('2025-09-01') TO ('2025-10-01');

-- Example: Creating a materialized view for latest inspection per asset
CREATE MATERIALIZED VIEW latest_inspections AS
SELECT DISTINCT ON (asset_id) *
FROM inspections
ORDER BY asset_id, performed_at DESC;

-- Refresh materialized view example
-- REFRESH MATERIALIZED VIEW latest_inspections;

-- Example: Running EXPLAIN ANALYZE on a query for latest inspection per asset
EXPLAIN ANALYZE
SELECT i.*
FROM inspections i
INNER JOIN (
  SELECT asset_id, MAX(performed_at) AS max_performed_at
  FROM inspections
  GROUP BY asset_id
) latest ON i.asset_id = latest.asset_id AND i.performed_at = latest.max_performed_at;

-- Example: Creating an index on status and performed_at
CREATE INDEX idx_inspections_status_performed_at ON inspections(status, performed_at DESC);
