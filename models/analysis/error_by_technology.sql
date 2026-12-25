-- How far off are the forecasts, per technology and year? Weighted error = total miss / total output, so night hours cannot distort it.
select
    d.year,
    t.technology,
    sum(g.actual_mwh) / 1e6 as actual_twh,
    sum(abs(g.error_mwh)) / sum(g.actual_mwh) as weighted_error,
    sum(g.error_mwh) / sum(g.actual_mwh) as bias
from {{ ref('fct_generation') }} g
join {{ ref('dim_hour') }} h using (hour_utc)
join {{ ref('dim_date') }} d using (date)
join {{ ref('dim_technology') }} t using (technology_key)
group by all
