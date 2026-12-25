-- When prices fall below zero, does output still follow the forecast? If producers switch off, the "error" is a choice, not a mistake.
select
    s.is_negative_price,
    count(*) as hours,
    avg(s.forecast_mwh) as avg_forecast_mwh,
    avg(s.net_error_mwh) as avg_net_error_mwh,
    avg((s.net_error_mwh < 0)::int) as share_below_forecast,
    sum(s.abs_error_mwh) / (select sum(abs_error_mwh) from {{ ref('fct_system_hour') }}) as share_of_all_error
from {{ ref('fct_system_hour') }} s
group by s.is_negative_price
