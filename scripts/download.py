"""Downloads hourly prices, wind and solar forecasts and actual output for Germany (2023-2025) from SMARD.

Source: Bundesnetzagentur | SMARD.de, CC BY 4.0. No login needed. About 1,100 small files, saved as one Parquet file.
"""
import datetime as dt, json, os, ssl, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
from zoneinfo import ZoneInfo

import certifi, duckdb

BASE = "https://www.smard.de/app/chart_data"
SERIES = {  # id: (region, name)
    4169: ("DE-LU", "price_day_ahead"),
    123: ("DE", "forecast_wind_onshore"), 3791: ("DE", "forecast_wind_offshore"), 125: ("DE", "forecast_solar"),
    4067: ("DE", "actual_wind_onshore"), 1225: ("DE", "actual_wind_offshore"), 4068: ("DE", "actual_solar"),
}
BERLIN = ZoneInfo("Europe/Berlin")
START = int(dt.datetime(2023, 1, 1, tzinfo=BERLIN).timestamp() * 1000)
END = int(dt.datetime(2026, 1, 1, tzinfo=BERLIN).timestamp() * 1000)
CTX = ssl.create_default_context(cafile=certifi.where())


def get(url):
    for attempt in range(5):
        try:
            with urllib.request.urlopen(url, timeout=60, context=CTX) as r:
                return json.load(r)
        except OSError:
            time.sleep(3 * (attempt + 1))
    raise RuntimeError(url)


def main():
    out = "data/raw/smard.parquet"
    if os.path.exists(out):
        return print("data already there")
    os.makedirs("data/raw", exist_ok=True)
    jobs = []
    for sid, (region, _) in SERIES.items():
        weeks = get(f"{BASE}/{sid}/{region}/index_hour.json")["timestamps"]
        jobs += [(sid, region, w) for w in weeks if START - 8 * 86400000 < w < END]

    def week(job):
        sid, region, w = job
        rows = get(f"{BASE}/{sid}/{region}/{sid}_{region}_hour_{w}.json")["series"]
        return [(SERIES[sid][1], t, v) for t, v in rows if START <= t < END]

    with ThreadPoolExecutor(4) as pool, open("data/raw/smard.csv", "w") as f:
        f.write("series,ts_ms,value\n")
        for rows in pool.map(week, jobs):
            f.writelines(f"{s},{t},{'' if v is None else v}\n" for s, t, v in rows)
    duckdb.sql(f"copy (from read_csv('data/raw/smard.csv') order by series, ts_ms) to '{out}' (format parquet, compression zstd)")
    os.remove("data/raw/smard.csv")
    print(duckdb.sql(f"select series, count(*) as hours, count(value) as filled from '{out}' group by 1 order by 1"))


main()
