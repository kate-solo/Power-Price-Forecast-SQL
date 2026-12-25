-- Every year must have exactly one 23-hour day in March, one 25-hour day in October and no other odd day.
{{ config(tags=['full_data']) }}
select
    year,
    count(*) filter (where month_no = 3 and hours_in_day = 23) as short_days,
    count(*) filter (where month_no = 10 and hours_in_day = 25) as long_days,
    count(*) filter (where hours_in_day <> 24) as odd_days
from {{ ref('dim_date') }}
group by year
having short_days <> 1 or long_days <> 1 or odd_days <> 2
