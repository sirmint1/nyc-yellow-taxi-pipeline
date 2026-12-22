
-- Automated data quality checks

SELECT
    'Empty warehouse' AS check_name,
    CASE
        WHEN COUNT(*) = 0 THEN 1
        ELSE 0
    END AS issue_count,
    'ERROR' AS severity
FROM warehouse.fact_trips

UNION ALL

SELECT
    'Duplicate trip keys',
    COUNT(*) - COUNT(DISTINCT trip_key),
    'ERROR'
FROM warehouse.fact_trips

UNION ALL

SELECT
    'Null fares',
    COUNT(*) FILTER (WHERE fare_amount IS NULL),
    'ERROR'
FROM warehouse.fact_trips

UNION ALL

SELECT
    'Negative fares',
    COUNT(*) FILTER (WHERE fare_amount < 0),
    'WARNING'
FROM warehouse.fact_trips

UNION ALL

SELECT
    'Negative total amounts',
    COUNT(*) FILTER (WHERE total_amount < 0),
    'WARNING'
FROM warehouse.fact_trips

UNION ALL

SELECT
    'Zero trip durations',
    COUNT(*) FILTER (WHERE trip_duration_minutes = 0),
    'WARNING'
FROM warehouse.fact_trips

UNION ALL

SELECT
    'Extreme total amounts',
    COUNT(*) FILTER (WHERE total_amount > 1000),
    'WARNING'
FROM warehouse.fact_trips;
