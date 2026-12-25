-- Which season and three-hour block carries the most money at risk per hour?
select
    d.season,
    s.time_block,
    count(*) as hours,
    avg(s.abs_error_mwh) as avg_error_mwh,
    avg(s.price_eur_mwh) as avg_price,
    avg(s.error_value_eur) as avg_error_value_eur,
    rank() over (order by avg(s.error_value_eur) desc) as value_rank
from {{ ref('fct_system_hour') }} s
join {{ ref('dim_date') }} d using (date)
group by all
