{{ config(
    materialized='table',
    schema='silver'
) }}

SELECT
    driver_id,
    first_name,
    last_name,
    phone_number,
    vehicle_id,
    driver_rating,
    city,
    last_updated_timestamp,
    CONCAT(first_name, ' ', last_name) AS full_name,
    CASE
        WHEN driver_rating >= 4.5 THEN 'Excellent'
        WHEN driver_rating >= 4.0 THEN 'Good'
        WHEN driver_rating >= 3.5 THEN 'Average'
        ELSE 'Below Average'
    END AS rating_category
FROM {{ ref('bronze_drivers') }}