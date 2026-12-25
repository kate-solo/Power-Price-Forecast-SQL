-- One row per calendar day.
select
    date,
    year(date) as year,
    quarter(date) as quarter,
    month(date) as month_no,
    strftime(date, '%b') as month_name,
    case when month(date) in (12, 1, 2) then 'Winter' when month(date) <= 5 then 'Spring'
         when month(date) <= 8 then 'Summer' else 'Autumn' end as season,
    isodow(date) as weekday_no,
    strftime(date, '%a') as weekday,
    isodow(date) >= 6 as is_weekend,
    count(*) as hours_in_day
from {{ ref('dim_hour') }}
group by date
