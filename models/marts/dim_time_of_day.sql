-- One row per clock hour, with the three-hour block it belongs to.
select distinct local_hour, lpad(local_hour::varchar, 2, '0') || ':00' as hour_label, time_block from {{ ref('dim_hour') }}
