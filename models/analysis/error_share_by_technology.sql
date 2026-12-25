-- Which technology causes the most missed energy, and which one is hardest to forecast for its size?
select
    t.technology,
    sum(g.actual_mwh) / sum(sum(g.actual_mwh)) over () as share_of_output,
    sum(abs(g.error_mwh)) / sum(sum(abs(g.error_mwh))) over () as share_of_error,
    sum(abs(g.error_mwh)) / sum(g.actual_mwh) as weighted_error
from {{ ref('fct_generation') }} g
join {{ ref('dim_technology') }} t using (technology_key)
group by t.technology
