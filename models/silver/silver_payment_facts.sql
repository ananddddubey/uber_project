{{ config(
    materialized='table',
    schema='silver'
) }}

WITH payments_clean AS (
    SELECT
        payment_id,
        trip_id,
        customer_id,
        payment_method,
        payment_status,
        CAST(amount AS DOUBLE) AS amount,
        CAST(transaction_time AS TIMESTAMP) AS transaction_time,
        last_updated_timestamp,
        DATE(CAST(transaction_time AS TIMESTAMP)) AS transaction_date,
        HOUR(CAST(transaction_time AS TIMESTAMP)) AS transaction_hour
    FROM {{ ref('bronze_payments') }}
    WHERE payment_status = 'completed'
)

SELECT
    p.*,
    c.full_name AS customer_name,
    c.city AS customer_city,
    t.fare_amount AS trip_fare,
    t.distance_km AS trip_distance,
    t.driver_id,
    t.vehicle_id,
    CASE
        WHEN t.fare_amount IS NOT NULL AND t.fare_amount > 0
        THEN p.amount / t.fare_amount
        ELSE NULL
    END AS payment_to_fare_ratio
FROM payments_clean p
LEFT JOIN {{ ref('silver_customer_dim') }} c ON p.customer_id = c.customer_id
LEFT JOIN {{ ref('silver_trip_facts') }} t ON p.trip_id = t.trip_id