{{ config(
    materialized='table',
    schema='silver'
) }}

SELECT
    location_id,
    city,
    state,
    country,
    latitude,
    longitude,
    last_updated_timestamp,
    CONCAT(city, ', ', state, ', ', country) AS full_location
FROM {{ ref('bronze_locations') }}