-- The answer key for the Power BI report: every measure, in total and under five filters. DAX must return the same numbers.
with filters(filter_name) as (values ('Total'), ('Year = 2025'), ('Season = Winter'), ('Time block = 18-21'), ('Technology = Solar'), ('Year = 2024 and Season = Summer')),
system_rows as (
    select s.*, d.year, d.season from {{ ref('fct_system_hour') }} s join {{ ref('dim_date') }} d using (date)
),
generation_rows as (
    select g.*, h.time_block, d.year, d.season, t.technology
    from {{ ref('fct_generation') }} g
    join {{ ref('dim_hour') }} h using (hour_utc) join {{ ref('dim_date') }} d using (date) join {{ ref('dim_technology') }} t using (technology_key)
),
generation_measures as (
    select f.filter_name,
        sum(g.actual_mwh) / 1e6 as "Actual TWh",
        sum(g.forecast_mwh) / 1e6 as "Forecast TWh",
        sum(abs(g.error_mwh)) / sum(g.actual_mwh) as "Technology Error %",
        sum(g.error_mwh) / sum(g.actual_mwh) as "Bias %"
    from filters f join generation_rows g on {{ powerbi_filter('g', true) }}
    group by f.filter_name
),
system_measures as (
    select f.filter_name,
        sum(s.abs_error_mwh) / sum(s.actual_mwh) as "Net Error %",
        sum(s.error_value_eur) / 1e6 as "Error Value EUR m",
        avg(s.price_eur_mwh) as "Average Price EUR/MWh",
        sum(s.is_negative_price::int) as "Negative Price Hours",
        avg((s.net_error_mwh < 0)::int) filter (where s.is_negative_price) as "Below Forecast When Negative %"
    from filters f join system_rows s on {{ powerbi_filter('s', false) }}
    group by f.filter_name
)
select g.*, s.* exclude (filter_name) from generation_measures g left join system_measures s using (filter_name)
