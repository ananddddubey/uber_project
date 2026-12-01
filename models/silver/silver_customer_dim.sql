{{ config(
    materialized='table',
    schema='silver'
) }}

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone_number,
    city,
    signup_date,
    last_updated_timestamp,
    CONCAT(first_name, ' ', last_name) AS full_name,
    DATE_DIFF(CURRENT_DATE(), CAST(signup_date AS DATE), DAY) AS days_since_signup
FROM {{ ref('bronze_customers') }}