{{ config(
    materialized='incremental',
    unique_key=['RATE_DATE', 'BASE_CURRENCY', 'TARGET_CURRENCY']
) }}

SELECT
    RATE_DATE,
    BASE_CURRENCY,
    TARGET_CURRENCY,
    EXCHANGE_RATE,
    LOADED_AT
FROM {{ ref('stg_fx_rates') }}

{% if is_incremental() %}
  WHERE LOADED_AT > (SELECT MAX(LOADED_AT) FROM {{ this }})
{% endif %}