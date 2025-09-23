
-- a. Get the latest inspection for each asset
SELECT i.*
FROM inspections i
INNER JOIN (
    SELECT asset_id, MAX(performed_at) AS max_performed_at
    FROM inspections
    GROUP BY asset_id
) latest ON i.asset_id = latest.asset_id AND i.performed_at = latest.max_performed_at;

-- b. Find all assets with more than 2 failed inspections in the last 6 months
SELECT a.*
FROM assets a
WHERE a.id IN (
    SELECT asset_id
    FROM inspections
    WHERE status = 'fail'
      AND performed_at >= (CURRENT_DATE - INTERVAL '6 months')
    GROUP BY asset_id
    HAVING COUNT(*) > 2
);

-- c. Return the top 5 assets with the most recent work orders, including their last work order date
SELECT a.*, w.last_workorder_date
FROM (
    SELECT asset_id, MAX(created_at) AS last_workorder_date
    FROM work_orders
    GROUP BY asset_id
    ORDER BY MAX(created_at) DESC
    LIMIT 5
) w
JOIN assets a ON a.id = w.asset_id;

-- d. For a given asset type (e.g., hydrant), return the average inspection score grouped by city district
SELECT a.city_district, AVG(i.score) AS avg_score
FROM inspections i
JOIN assets a ON i.asset_id = a.id
WHERE a.asset_type = 'hydrant'
GROUP BY a.city_district
ORDER BY a.city_district;
