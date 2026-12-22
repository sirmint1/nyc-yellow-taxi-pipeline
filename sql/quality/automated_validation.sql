
-- Automated warehouse validation

SELECT
    'Fact trips' AS table_name,
    COUNT(*) AS total_rows
FROM warehouse.fact_trips

UNION ALL

SELECT 'Dim date', COUNT(*)
FROM warehouse.dim_date

UNION ALL

SELECT 'Dim vendor', COUNT(*)
FROM warehouse.dim_vendor

UNION ALL

SELECT 'Dim ratecode', COUNT(*)
FROM warehouse.dim_ratecode

UNION ALL

SELECT 'Dim payment type', COUNT(*)
FROM warehouse.dim_payment_type

UNION ALL

SELECT 'Dim location', COUNT(*)
FROM warehouse.dim_location

UNION ALL

SELECT 'Fact trips cleaned', COUNT(*)
FROM warehouse.fact_trips_cleaned;

