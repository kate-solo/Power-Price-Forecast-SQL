-- One row per real hour, with German clock time next to it. The clock runs 23 hours in late March and 25 in late October,
-- so clock time alone is not a key: hour_utc is.
with local as (
    select distinct hour_utc, hour_utc + interval 1 hour * {{ berlin_offset('hour_utc') }} as local_time
    from {{ ref('stg_smard_hour') }}
)
select
    hour_utc,
    local_time::date as date,
    hour(local_time) as local_hour,
    lpad((hour(local_time) // 3 * 3)::varchar, 2, '0') || '-' || lpad((hour(local_time) // 3 * 3 + 3)::varchar, 2, '0') as time_block
from local
