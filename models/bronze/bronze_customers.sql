{{ config(
    materialized='view'
) }}

SELECT * FROM {{ source('uber_raw', 'customers') }}