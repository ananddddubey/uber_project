{{ config(
    materialized='table',
    schema='gold'
) }}

WITH driver_earnings AS (
    SELECT
        d.driver_id,
        d.full_name AS driver_name,
        d.driver_rating,
        d.rating_category,
        d.city,
        DATE_TRUNC('MONTH', t.trip_start_time) AS earning_month,
        COUNT(*) AS total_trips,
        SUM(t.fare_amount) AS total_fare,
        SUM(t.distance_km) AS total_distance_km,
        AVG(t.fare_amount) AS avg_fare_per_trip,
        AVG(t.trip_duration_minutes) AS avg_trip_duration_minutes,
        SUM(t.fare_amount) / NULLIF(SUM(t.distance_km), 0) AS avg_fare_per_km,
        COUNT(DISTINCT t.customer_id) AS unique_customers
    FROM {{ ref('silver_trip_facts') }} t
    JOIN {{ ref('silver_driver_dim') }} d ON t.driver_id = d.driver_id
    GROUP BY d.driver_id, d.full_name, d.driver_rating, d.rating_category, d.city, DATE_TRUNC('MONTH', t.trip_start_time)
),

monthly_driver_rank AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY earning_month ORDER BY total_fare DESC) AS monthly_rank
    FROM driver_earnings
),

driver_lifetime AS (
    SELECT
        driver_id,
        driver_name,
        driver_rating,
        rating_category,
        city,
        COUNT(*) AS lifetime_trips,
        SUM(total_fare) AS lifetime_earnings,
        SUM(total_distance_km) AS lifetime_distance_km,
        AVG(avg_fare_per_trip) AS lifetime_avg_fare,
        MIN(earning_month) AS first_month,
        MAX(earning_month) AS last_month
    FROM driver_earnings
    GROUP BY driver_id, driver_name, driver_rating, rating_category, city
)

SELECT
    de.*,
    dl.lifetime_trips,
    dl.lifetime_earnings,
    dl.lifetime_distance_km,
    dl.lifetime_avg_fare,
    dl.first_month,
    dl.last_month,
    CASE
        WHEN de.monthly_rank = 1 THEN 'Top Earner'
        WHEN de.monthly_rank <= 5 THEN 'Top 5'
        WHEN de.monthly_rank <= 10 THEN 'Top 10'
        ELSE 'Regular'
    END AS performance_tier
FROM monthly_driver_rank de
JOIN driver_lifetime dl ON de.driver_id = dl.driver_id
ORDER BY de.earning_month DESC, de.monthly_rank