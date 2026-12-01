{{ config(
    materialized='table',
    schema='silver'
) }}

SELECT
    vehicle_id,
    license_plate,
    model,
    make,
    year,
    vehicle_type,
    last_updated_timestamp,
    CONCAT(make, ' ', model) AS vehicle_name,
    YEAR(CURRENT_DATE()) - CAST(year AS INT) AS vehicle_age_years
FROM {{ ref('bronze_vehicles') }}