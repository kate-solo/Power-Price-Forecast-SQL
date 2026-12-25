#!/bin/bash
# Breaks the project on purpose, twice, and expects the dbt tests to fail each time.
set -uo pipefail
cd "$(dirname "$0")/.."; mkdir -p data/raw/broken logs; ok=0
run() { POWER_DB=broken.duckdb dbt build --profiles-dir . "$@" > logs/negative.log 2>&1; code=$?; grep -E "Failed" logs/negative.log; [ $code -ne 0 ] && ok=$((ok+1)); rm -f broken.duckdb; }
echo "1) one day of prices counted twice"
python -c "
import duckdb
duckdb.sql(\"\"\"copy (from 'data/raw/smard.parquet' union all from 'data/raw/smard.parquet' where series = 'price_day_ahead' and epoch_ms(ts_ms)::date = date '2025-05-11')
to 'data/raw/broken/smard.parquet' (format parquet)\"\"\")"
run --vars '{data_dir: data/raw/broken}'
echo "2) clock change removed"
cp macros/berlin_offset.sql logs/keep.sql
sed -i.bak 's/then 2 else 1 end/then 1 else 1 end/' macros/berlin_offset.sql && rm -f macros/berlin_offset.sql.bak
run
cp logs/keep.sql macros/berlin_offset.sql; rm -rf data/raw/broken logs/keep.sql
[ $ok -eq 2 ] && echo "GOOD: both faults were caught" || { echo "BAD: a fault passed"; exit 1; }
