-- At what time of day does a miss cost most? A miss is largest at midday but dearest in the evening, when prices peak.
with per_hour as (
    select
        s.local_hour,
        avg(s.abs_error_mwh) as avg_error_mwh,
        sum(s.abs_error_mwh) / sum(s.actual_mwh) as weighted_error,
        avg(s.price_eur_mwh) as avg_price,
        sum(s.error_value_eur) / count(distinct d.year) as error_value_eur_per_year,
        sum(s.shortfall_mwh * greatest(s.price_eur_mwh, 0)) / count(distinct d.year) as shortfall_value_eur_per_year
    from {{ ref('fct_system_hour') }} s
    join {{ ref('dim_date') }} d using (date)
    group by s.local_hour
)
select
    *,
    error_value_eur_per_year / sum(error_value_eur_per_year) over () as share_of_value,
    rank() over (order by error_value_eur_per_year desc) as value_rank,
    rank() over (order by avg_error_mwh desc) as error_rank,
    -- second view: count only missing energy that had to be bought
    rank() over (order by shortfall_value_eur_per_year desc) as shortfall_value_rank
from per_hour
