with source as (
    select * from {{ source('banking_raw', 'fx_rates') }}
),

cleaned as (
    select
        cast(rate_date as date) as rate_date,
        upper(trim(base_currency)) as base_currency,
        upper(trim(target_currency)) as target_currency,
        cast(exchange_rate as double) as exchange_rate,
        cast(loaded_at as timestamp_ntz) as loaded_at
    from source
    where rate_date is not null
      and exchange_rate is not null
)

select * from cleaned