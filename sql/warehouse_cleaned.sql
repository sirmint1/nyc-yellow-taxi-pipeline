-- ============================================
-- NYC Yellow Taxi Data
-- Warehouse Cleaning: Further transformations and data quality flags
-- ============================================

DROP TABLE IF EXISTS warehouse.fact_trips_cleaned;

CREATE TABLE warehouse.fact_trips_cleaned AS
SELECT *
FROM warehouse.fact_trips;


ALTER TABLE warehouse.fact_trips_cleaned
ADD COLUMN data_quality_flag VARCHAR(100);


UPDATE warehouse.fact_trips_cleaned
SET data_quality_flag = 'Negative fare'
WHERE fare_amount < 0;


UPDATE warehouse.fact_trips_cleaned
SET data_quality_flag =
    CASE
        WHEN data_quality_flag IS NULL
            THEN 'Negative total amount'
        ELSE data_quality_flag || ', Negative total amount'
    END
WHERE total_amount < 0;


UPDATE warehouse.fact_trips_cleaned
SET data_quality_flag =
    CASE
        WHEN data_quality_flag IS NULL
            THEN 'Extreme total amount'
        ELSE data_quality_flag || ', Extreme total amount'
    END
WHERE total_amount > 1000;


UPDATE warehouse.fact_trips_cleaned
SET data_quality_flag =
    CASE
        WHEN data_quality_flag IS NULL
            THEN 'Zero trip duration'
        ELSE data_quality_flag || ', Zero trip duration'
    END
WHERE trip_duration_minutes = 0;


UPDATE warehouse.fact_trips_cleaned
SET data_quality_flag = CONCAT_WS(', ',
    NULLIF(data_quality_flag, ''),

    CASE WHEN passenger_count = 0
        THEN 'Zero passengers' END,

    CASE WHEN passenger_count > 6
        THEN 'Unusually high passenger count' END,

    CASE WHEN fare_amount = 0
        THEN 'Zero fare' END,

    CASE WHEN trip_distance = 0
        THEN 'Zero trip distance' END,

    CASE WHEN fare_amount > 1000
        THEN 'Extreme fare amount' END
)
WHERE
    passenger_count = 0
    OR passenger_count > 6
    OR fare_amount = 0
    OR trip_distance = 0
    OR fare_amount > 1000;


    
-- select * from warehouse.fact_trips_cleaned 
-- where data_quality_flag is not null
-- limit 10;



-- SELECT
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Negative fare%') AS negative_fares,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Negative total amount%') AS negative_totals,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Extreme total amount%') AS extreme_totals,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Zero trip duration%') AS zero_durations,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Zero passengers%') AS zero_passengers,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Unusually high passenger count%') AS high_passenger_counts,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Zero fare%') AS zero_fares,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Zero trip distance%') AS zero_distances,
--     COUNT(*) FILTER (WHERE data_quality_flag LIKE '%Extreme fare amount%') AS extreme_fares
-- FROM warehouse.fact_trips_cleaned;



-- SELECT
--     COUNT(*) AS total_trips,
--     COUNT(*) FILTER (
--         WHERE data_quality_flag IS NOT NULL
--     ) AS flagged_trips,
--     COUNT(*) FILTER (
--         WHERE data_quality_flag IS NULL
--     ) AS unflagged_trips
-- FROM warehouse.fact_trips_cleaned;


-- SELECT
--     (SELECT COUNT(*) FROM warehouse.fact_trips) AS original_trips,
--     (SELECT COUNT(*) FROM warehouse.fact_trips_cleaned) AS cleaned_trips;


-- SELECT COUNT(*) AS mismatched_records
-- FROM warehouse.fact_trips o
-- JOIN warehouse.fact_trips_cleaned c
--     ON o.trip_key = c.trip_key
-- WHERE
--     o.fare_amount IS DISTINCT FROM c.fare_amount
--     OR o.total_amount IS DISTINCT FROM c.total_amount
--     OR o.trip_distance IS DISTINCT FROM c.trip_distance
--     OR o.trip_duration_minutes IS DISTINCT FROM c.trip_duration_minutes;


-- --## function that counts the number of trips with multiple data quality flags
-- SELECT
--     COUNT(*) AS multiple_flag_trips
-- FROM warehouse.fact_trips_cleaned
-- WHERE data_quality_flag LIKE '%,%';

-- --## function that counts the number of trips for each data quality flag and returns the top 15 flags with the highest trip counts
-- SELECT
--     data_quality_flag,
--     COUNT(*) AS trip_count
-- FROM warehouse.fact_trips_cleaned
-- WHERE data_quality_flag IS NOT NULL
-- GROUP BY data_quality_flag
-- ORDER BY trip_count DESC
-- LIMIT 15;




-- SELECT COUNT(*) AS unflagged_anomalies
-- FROM warehouse.fact_trips_cleaned
-- WHERE data_quality_flag IS NULL
-- AND (
--     fare_amount < 0
--     OR total_amount < 0
--     OR total_amount > 1000
--     OR fare_amount > 1000
--     OR trip_duration_minutes = 0
--     OR passenger_count = 0
--     OR passenger_count > 6
--     OR fare_amount = 0
--     OR trip_distance = 0
-- );