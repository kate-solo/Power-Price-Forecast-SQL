-- Plan versus actual: one row per hour and technology, in MWh. Error = actual minus forecast.
with split as (
    select hour_utc, split_part(series, '_', 1) as kind, substr(series, instr(series, '_') + 1) as technology_key, value
    from {{ ref('stg_smard_hour') }}
    where series not like 'price%'
)
select
    hour_utc,
    technology_key,
    max(value) filter (where kind = 'forecast') as forecast_mwh,
    max(value) filter (where kind = 'actual') as actual_mwh,
    max(value) filter (where kind = 'actual') - max(value) filter (where kind = 'forecast') as error_mwh
from split
group by all
