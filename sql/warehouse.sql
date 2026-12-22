-- ============================================
-- NYC Yellow Taxi Data
-- Warehouse: Dimension Tables
-- ============================================

-- Remove existing fact table first
DROP TABLE IF EXISTS warehouse.fact_trips;

-- Remove existing dimension tables
DROP TABLE IF EXISTS warehouse.dim_date;
DROP TABLE IF EXISTS warehouse.dim_vendor;
DROP TABLE IF EXISTS warehouse.dim_ratecode;
DROP TABLE IF EXISTS warehouse.dim_payment_type;
DROP TABLE IF EXISTS warehouse.dim_location;


-- 1. DATE DIMENSION
CREATE TABLE warehouse.dim_date (
    date_key INTEGER PRIMARY KEY,
    date_value DATE UNIQUE,
    year INTEGER,
    quarter INTEGER,
    month INTEGER,
    month_name VARCHAR(15),
    day INTEGER,
    day_of_week INTEGER,
    day_name VARCHAR(15),
    is_weekend BOOLEAN
);

INSERT INTO warehouse.dim_date
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER,
    d::DATE,
    EXTRACT(YEAR FROM d)::INTEGER,
    EXTRACT(QUARTER FROM d)::INTEGER,
    EXTRACT(MONTH FROM d)::INTEGER,
    TO_CHAR(d, 'FMMonth'),
    EXTRACT(DAY FROM d)::INTEGER,
    EXTRACT(DOW FROM d)::INTEGER,
    TO_CHAR(d, 'FMDay'),
    EXTRACT(DOW FROM d) IN (0, 6)
FROM (
    SELECT generate_series(
        MIN(tpep_pickup_datetime::DATE),
        MAX(tpep_dropoff_datetime::DATE),
        INTERVAL '1 day'
    ) AS d
    FROM staging.yellow_taxi_trips
) dates;


-- 2. VENDOR DIMENSION
CREATE TABLE warehouse.dim_vendor (
    vendor_id INTEGER PRIMARY KEY
);

INSERT INTO warehouse.dim_vendor
SELECT DISTINCT "VendorID"::INTEGER
FROM staging.yellow_taxi_trips
WHERE "VendorID" IS NOT NULL;


-- 3. RATE CODE DIMENSION
CREATE TABLE warehouse.dim_ratecode (
    ratecode_id INTEGER PRIMARY KEY
);

INSERT INTO warehouse.dim_ratecode
SELECT DISTINCT "RatecodeID"::INTEGER
FROM staging.yellow_taxi_trips
WHERE "RatecodeID" IS NOT NULL;


-- 4. PAYMENT TYPE DIMENSION
CREATE TABLE warehouse.dim_payment_type (
    payment_type INTEGER PRIMARY KEY
);

INSERT INTO warehouse.dim_payment_type
SELECT DISTINCT payment_type
FROM staging.yellow_taxi_trips
WHERE payment_type IS NOT NULL;


-- 5. LOCATION DIMENSION
CREATE TABLE warehouse.dim_location (
    location_id INTEGER PRIMARY KEY
);

INSERT INTO warehouse.dim_location
SELECT "PULocationID"::INTEGER
FROM staging.yellow_taxi_trips
WHERE "PULocationID" IS NOT NULL

UNION

SELECT "DOLocationID"::INTEGER
FROM staging.yellow_taxi_trips
WHERE "DOLocationID" IS NOT NULL;



-- ============================================
-- ENRICH LOCATION DIMENSION
-- ============================================

-- Add descriptive columns
ALTER TABLE warehouse.dim_location
ADD COLUMN IF NOT EXISTS borough VARCHAR(50);

ALTER TABLE warehouse.dim_location
ADD COLUMN IF NOT EXISTS zone VARCHAR(100);

ALTER TABLE warehouse.dim_location
ADD COLUMN IF NOT EXISTS service_zone VARCHAR(50);


-- Populate location descriptions
UPDATE warehouse.dim_location AS d

SET
    borough = z."Borough",
    zone = z."Zone",
    service_zone = z."service_zone"

FROM raw.taxi_zone_lookup AS z

WHERE d.location_id = z."LocationID";




-- ============================================
-- NYC Yellow Taxi Data
-- Warehouse: Fact Table
-- ============================================

-- Create fact table
CREATE TABLE warehouse.fact_trips (

    trip_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Dimension keys
    pickup_date_key INTEGER REFERENCES warehouse.dim_date(date_key),
    dropoff_date_key INTEGER REFERENCES warehouse.dim_date(date_key),

    vendor_id INTEGER REFERENCES warehouse.dim_vendor(vendor_id),
    ratecode_id INTEGER REFERENCES warehouse.dim_ratecode(ratecode_id),
    payment_type INTEGER REFERENCES warehouse.dim_payment_type(payment_type),

    pickup_location_id INTEGER REFERENCES warehouse.dim_location(location_id),
    dropoff_location_id INTEGER REFERENCES warehouse.dim_location(location_id),

    -- Trip details
    pickup_datetime TIMESTAMP,
    dropoff_datetime TIMESTAMP,
    passenger_count DOUBLE PRECISION,
    trip_distance DOUBLE PRECISION,
    trip_duration_minutes DOUBLE PRECISION,

    -- Financial measures
    fare_amount DOUBLE PRECISION,
    extra DOUBLE PRECISION,
    mta_tax DOUBLE PRECISION,
    tip_amount DOUBLE PRECISION,
    tolls_amount DOUBLE PRECISION,
    improvement_surcharge DOUBLE PRECISION,
    total_amount DOUBLE PRECISION,
    congestion_surcharge DOUBLE PRECISION,
    airport_fee DOUBLE PRECISION,
    cbd_congestion_fee DOUBLE PRECISION
);


-- Insert trip records into fact table
INSERT INTO warehouse.fact_trips (

    pickup_date_key,
    dropoff_date_key,
    vendor_id,
    ratecode_id,
    payment_type,
    pickup_location_id,
    dropoff_location_id,
    pickup_datetime,
    dropoff_datetime,
    passenger_count,
    trip_distance,
    trip_duration_minutes,
    fare_amount,
    extra,
    mta_tax,
    tip_amount,
    tolls_amount,
    improvement_surcharge,
    total_amount,
    congestion_surcharge,
    airport_fee,
    cbd_congestion_fee

)

SELECT

    TO_CHAR(tpep_pickup_datetime::DATE, 'YYYYMMDD')::INTEGER,
    TO_CHAR(tpep_dropoff_datetime::DATE, 'YYYYMMDD')::INTEGER,

    "VendorID"::INTEGER,
    "RatecodeID"::INTEGER,
    payment_type,

    "PULocationID"::INTEGER,
    "DOLocationID"::INTEGER,

    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    passenger_count,
    trip_distance,

    EXTRACT(EPOCH FROM (
        tpep_dropoff_datetime - tpep_pickup_datetime
    )) / 60.0,

    fare_amount,
    extra,
    mta_tax,
    tip_amount,
    tolls_amount,
    improvement_surcharge,
    total_amount,
    congestion_surcharge,
    "Airport_fee",
    cbd_congestion_fee

FROM staging.yellow_taxi_trips;


-- Create indexes for commonly queried columns
CREATE INDEX idx_fact_pickup_date
ON warehouse.fact_trips (pickup_date_key);

CREATE INDEX idx_fact_pickup_location
ON warehouse.fact_trips (pickup_location_id);

CREATE INDEX idx_fact_payment_type
ON warehouse.fact_trips (payment_type);
