-- ============================================
-- NYC Yello Taxi Data
-- Staging: Cleaned raw data
-- ============================================

-- Remove the previous staging table if it exists
DROP TABLE IF EXISTS staging.yellow_taxi_trips;


-- Create a cleaned staging table
CREATE TABLE staging.yellow_taxi_trips AS

SELECT DISTINCT *
FROM raw.yellow_taxi_trips

WHERE
    -- Exclude records with missing passenger counts
    passenger_count IS NOT NULL

    -- Exclude records with missing timestamps
    AND tpep_pickup_datetime IS NOT NULL
    AND tpep_dropoff_datetime IS NOT NULL

    -- Exclude trips where dropoff is before pickup
    AND tpep_dropoff_datetime >= tpep_pickup_datetime;


-- Create an index to help with date-based queries
CREATE INDEX idx_staging_pickup_datetime
ON staging.yellow_taxi_trips (tpep_pickup_datetime);


-- Create an index to help with pickup location queries
CREATE INDEX idx_staging_pickup_location
ON staging.yellow_taxi_trips ("PULocationID");


-- Display completion message
SELECT 'Staging table created successfully!' AS status;
