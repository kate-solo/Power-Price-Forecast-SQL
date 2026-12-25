-- One row per series and hour. SMARD stamps each hour with its start in UTC, so no hour is lost or doubled here.
select
    series,
    epoch_ms(ts_ms)::timestamp as hour_utc,
    value
from read_parquet('{{ var("data_dir") }}/smard.parquet')
