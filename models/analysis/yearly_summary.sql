-- The yearly scorecard: output, forecast error, value of the error and negative-price hours, with change on the year before.
with y as (
    select
        d.year,
        sum(s.actual_mwh) / 1e6 as actual_twh,
        sum(s.abs_error_mwh) / sum(s.actual_mwh) as weighted_error,
        sum(s.error_value_eur) / 1e6 as error_value_eur_m,
        sum(s.shortfall_mwh * s.price_eur_mwh) / 1e6 as shortfall_value_eur_m,
        sum(s.surplus_mwh * s.price_eur_mwh) / 1e6 as surplus_value_eur_m,
        sum(s.is_negative_price::int) as negative_price_hours,
        sum((s.price_eur_mwh > 300)::int) as hours_above_300_eur,
        avg(s.price_eur_mwh) as avg_price
    from {{ ref('fct_system_hour') }} s
    join {{ ref('dim_date') }} d using (date)
    group by d.year
)
select *, error_value_eur_m / lag(error_value_eur_m) over (order by year) - 1 as error_value_change from y
