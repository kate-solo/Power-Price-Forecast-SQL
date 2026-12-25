"""Two months around the October 2025 clock change, for the automated tests."""
import duckdb
duckdb.sql("""copy (from 'data/raw/smard.parquet' where epoch_ms(ts_ms) between timestamp '2025-09-14 22:00' and timestamp '2025-11-15 22:00')
              to 'data/sample/smard.parquet' (format parquet, compression zstd)""")
