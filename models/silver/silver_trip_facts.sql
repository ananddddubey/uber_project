{{ config(
    materialized='table',
    schema='silver'
) }}

WITH trips_clean AS (
    SELECT
        trip_id,
        driver_id,
        customer_id,
        vehicle_id,
        CAST(trip_start_time AS TIMESTAMP) AS trip_start_time,
        CAST(trip_end_time AS TIMESTAMP) AS trip_end_time,
        start_location,
        end_location,
        CAST(distance_km AS DOUBLE) AS distance_km,
        CAST(fare_amount AS DOUBLE) AS fare_amount,
        payment_method,
        trip_status,
        last_updated_timestamp,
        CASE
            WHEN trip_end_time IS NOT NULL AND trip_start_time IS NOT NULL
            THEN TIMESTAMPDIFF(MINUTE, CAST(trip_start_time AS TIMESTAMP), CAST(trip_end_time AS TIMESTAMP))
            ELSE NULL
        END AS trip_duration_minutes,
        DATE(CAST(trip_start_time AS TIMESTAMP)) AS trip_date,
        HOUR(CAST(trip_start_time AS TIMESTAMP)) AS trip_hour
    FROM {{ ref('bronze_trips') }}
    WHERE trip_status = 'completed'
)

SELECT
    t.*,
    c.full_name AS customer_name,
    c.city AS customer_city,
    d.full_name AS driver_name,
    d.driver_rating,
    d.rating_category AS driver_rating_category,
    v.vehicle_name,
    v.vehicle_type,
    v.vehicle_age_years,
    sl.city AS start_city,
    sl.state AS start_state,
    el.city AS end_city,
    el.state AS end_state,
    CASE
        WHEN distance_km > 0 THEN fare_amount / distance_km
        ELSE NULL
    END AS fare_per_km
FROM trips_clean t
LEFT JOIN {{ ref('silver_customer_dim') }} c ON t.customer_id = c.customer_id
LEFT JOIN {{ ref('silver_driver_dim') }} d ON t.driver_id = d.driver_id
LEFT JOIN {{ ref('silver_vehicle_dim') }} v ON t.vehicle_id = v.vehicle_id
LEFT JOIN {{ ref('silver_location_dim') }} sl ON t.start_location = sl.location_id
LEFT JOIN {{ ref('silver_location_dim') }} el ON t.end_location = el.location_id