{{
    config(
        materialized='incremental',
        unique_key=['rate_date', 'base_currency', 'target_currency'],
        on_schema_change='fail'
    )
}}

with staged as (
    select * from {{ ref('stg_fx_rates') }}

    {% if is_incremental() %}
        where rate_date >= (
            select coalesce(dateadd(day, -1, max(rate_date)), '1900-01-01'::date)
            from {{ this }}
        )
    {% endif %}
),

deduplicated as (
    select
        rate_date,
        base_currency,
        target_currency,
        exchange_rate,
        loaded_at,
        row_number() over (
            partition by rate_date, base_currency, target_currency
            order by loaded_at desc
        ) as row_num
    from staged
)

select
    rate_date,
    base_currency,
    target_currency,
    exchange_rate,
    loaded_at
from deduplicated
where row_num = 1