{{ config(
    materialized='table',
    schema='gold'
) }}

WITH customer_first_trip AS (
    SELECT
        customer_id,
        MIN(trip_date) AS first_trip_date
    FROM {{ ref('silver_trip_facts') }}
    GROUP BY customer_id
),

customer_trips AS (
    SELECT
        t.customer_id,
        t.trip_date,
        cft.first_trip_date,
        DATE_DIFF(t.trip_date, cft.first_trip_date, WEEK) AS week_number,
        COUNT(*) OVER (PARTITION BY t.customer_id, DATE_DIFF(t.trip_date, cft.first_trip_date, WEEK)) AS trips_in_week,
        SUM(fare_amount) OVER (PARTITION BY t.customer_id, DATE_DIFF(t.trip_date, cft.first_trip_date, WEEK)) AS revenue_in_week
    FROM {{ ref('silver_trip_facts') }} t
    JOIN customer_first_trip cft ON t.customer_id = cft.customer_id
),

cohort_data AS (
    SELECT
        DATE_TRUNC('WEEK', first_trip_date) AS cohort_week,
        week_number,
        COUNT(DISTINCT customer_id) AS active_customers,
        COUNT(*) AS total_trips,
        SUM(fare_amount) AS total_revenue
    FROM customer_trips
    GROUP BY DATE_TRUNC('WEEK', first_trip_date), week_number
),

cohort_sizes AS (
    SELECT
        DATE_TRUNC('WEEK', first_trip_date) AS cohort_week,
        COUNT(DISTINCT customer_id) AS cohort_size
    FROM customer_first_trip
    GROUP BY DATE_TRUNC('WEEK', first_trip_date)
)

SELECT
    cd.cohort_week,
    cs.cohort_size,
    cd.week_number,
    cd.active_customers,
    ROUND(cd.active_customers * 100.0 / cs.cohort_size, 2) AS retention_rate_pct,
    cd.total_trips,
    cd.total_revenue,
    ROUND(cd.total_revenue / cd.active_customers, 2) AS avg_revenue_per_customer
FROM cohort_data cd
JOIN cohort_sizes cs ON cd.cohort_week = cs.cohort_week
ORDER BY cd.cohort_week, cd.week_number