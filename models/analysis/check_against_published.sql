-- Do our totals match the figures the regulator published?
with ours as (
    select year, 'negative_price_hours' as measure, negative_price_hours::double as value from {{ ref('yearly_summary') }}
    union all select year, 'hours_above_300_eur', hours_above_300_eur from {{ ref('yearly_summary') }}
    union all
    select year, case technology when 'Onshore wind' then 'wind_onshore_twh' when 'Offshore wind' then 'wind_offshore_twh' else 'solar_twh' end, actual_twh
    from {{ ref('error_by_technology') }}
)
select p.year, p.measure, p.published, o.value as ours, o.value / p.published - 1 as gap, p.tolerance,
    coalesce(abs(o.value / p.published - 1) <= p.tolerance, false) as matches
from {{ ref('published_figures') }} p
left join ours o using (year, measure)
