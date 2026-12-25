-- The fact table must not hold an hour twice for one technology.
select hour_utc, technology_key from {{ ref('fct_generation') }} group by all having count(*) > 1
