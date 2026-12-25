-- One row per hour for wind and solar together: the net miss, the day-ahead price and what the missed energy was worth.
-- The value uses the day-ahead price. It is not the real balancing cost, which SMARD does not give per producer.
with netted as (
    select hour_utc, sum(forecast_mwh) as forecast_mwh, sum(actual_mwh) as actual_mwh, sum(error_mwh) as net_error_mwh
    from {{ ref('fct_generation') }}
    group by hour_utc
)
select
    n.hour_utc,
    h.date,
    h.local_hour,
    h.time_block,
    n.forecast_mwh,
    n.actual_mwh,
    n.net_error_mwh,
    abs(n.net_error_mwh) as abs_error_mwh,
    p.value as price_eur_mwh,
    p.value < 0 as is_negative_price,
    greatest(-n.net_error_mwh, 0) as shortfall_mwh,
    greatest(n.net_error_mwh, 0) as surplus_mwh,
    abs(n.net_error_mwh) * abs(p.value) as error_value_eur
from netted n
join {{ ref('dim_hour') }} h using (hour_utc)
join {{ ref('stg_smard_hour') }} p on p.hour_utc = n.hour_utc and p.series = 'price_day_ahead'
