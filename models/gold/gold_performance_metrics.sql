{{ config(
    materialized='table',
    schema='gold'
) }}

WITH daily_metrics AS (
    SELECT
        DATE(trip_start_time) AS trip_date,
        COUNT(*) AS total_trips,
        COUNT(DISTINCT driver_id) AS active_drivers,
        COUNT(DISTINCT customer_id) AS active_customers,
        SUM(fare_amount) AS total_revenue,
        AVG(fare_amount) AS avg_fare,
        AVG(distance_km) AS avg_distance_km,
        AVG(trip_duration_minutes) AS avg_trip_duration,
        SUM(CASE WHEN trip_status = 'completed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS completion_rate_pct,
        SUM(CASE WHEN payment_method = 'cash' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS cash_pct,
        SUM(CASE WHEN payment_method = 'card' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS card_pct,
        SUM(CASE WHEN payment_method = 'wallet' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS wallet_pct
    FROM {{ ref('silver_trip_facts') }}
    GROUP BY DATE(trip_start_time)
),

hourly_metrics AS (
    SELECT
        trip_hour,
        COUNT(*) AS total_trips,
        AVG(fare_amount) AS avg_fare,
        AVG(distance_km) AS avg_distance_km,
        AVG(trip_duration_minutes) AS avg_trip_duration,
        COUNT(DISTINCT driver_id) AS active_drivers
    FROM {{ ref('silver_trip_facts') }}
    GROUP BY trip_hour
),

city_metrics AS (
    SELECT
        start_city AS city,
        COUNT(*) AS total_trips,
        COUNT(DISTINCT driver_id) AS active_drivers,
        COUNT(DISTINCT customer_id) AS active_customers,
        SUM(fare_amount) AS total_revenue,
        AVG(fare_amount) AS avg_fare,
        AVG(distance_km) AS avg_distance_km,
        AVG(trip_duration_minutes) AS avg_trip_duration,
        AVG(driver_rating) AS avg_driver_rating
    FROM {{ ref('silver_trip_facts') }}
    WHERE start_city IS NOT NULL
    GROUP BY start_city
),

vehicle_metrics AS (
    SELECT
        vehicle_type,
        COUNT(*) AS total_trips,
        AVG(fare_amount) AS avg_fare,
        AVG(distance_km) AS avg_distance_km,
        AVG(trip_duration_minutes) AS avg_trip_duration,
        AVG(vehicle_age_years) AS avg_vehicle_age,
        SUM(fare_amount) AS total_revenue
    FROM {{ ref('silver_trip_facts') }}
    WHERE vehicle_type IS NOT NULL
    GROUP BY vehicle_type
)

SELECT
    'daily' AS metric_type,
    CAST(trip_date AS STRING) AS dimension_value,
    total_trips,
    active_drivers,
    active_customers,
    total_revenue,
    avg_fare,
    avg_distance_km,
    avg_trip_duration,
    completion_rate_pct,
    cash_pct,
    card_pct,
    wallet_pct,
    NULL AS avg_driver_rating
FROM daily_metrics

UNION ALL

SELECT
    'hourly' AS metric_type,
    CAST(trip_hour AS STRING) AS dimension_value,
    total_trips,
    active_drivers,
    NULL AS active_customers,
    NULL AS total_revenue,
    avg_fare,
    avg_distance_km,
    avg_trip_duration,
    NULL AS completion_rate_pct,
    NULL AS cash_pct,
    NULL AS card_pct,
    NULL AS wallet_pct,
    NULL AS avg_driver_rating
FROM hourly_metrics

UNION ALL

SELECT
    'city' AS metric_type,
    city AS dimension_value,
    total_trips,
    active_drivers,
    active_customers,
    total_revenue,
    avg_fare,
    avg_distance_km,
    avg_trip_duration,
    NULL AS completion_rate_pct,
    NULL AS cash_pct,
    NULL AS card_pct,
    NULL AS wallet_pct,
    avg_driver_rating
FROM city_metrics

UNION ALL

SELECT
    'vehicle' AS metric_type,
    vehicle_type AS dimension_value,
    total_trips,
    NULL AS active_drivers,
    NULL AS active_customers,
    total_revenue,
    avg_fare,
    avg_distance_km,
    avg_trip_duration,
    NULL AS completion_rate_pct,
    NULL AS cash_pct,
    NULL AS card_pct,
    NULL AS wallet_pct,
    NULL AS avg_driver_rating
FROM vehicle_metrics

ORDER BY metric_type, dimension_value