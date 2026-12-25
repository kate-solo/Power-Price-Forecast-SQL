<!-- Generated from README.template.md by scripts/report.py; every number comes from results/summary.json. -->
# What Wind and Solar Forecast Errors Are Worth

**Business question:** when Germany's wind and solar forecasts are wrong, how much money is that, and at what time of day?

## Answer: {{error}} off, and dearest in the evening

**The day-ahead forecast misses actual wind and solar output by {{error}} on average, and the miss is worth most between 18:00 and 22:00.**
At day-ahead prices the missed energy is worth about {{value}} billion euros a year. That is a size estimate, not the real balancing bill.

## What I would recommend

1. **Put the effort where the money is.** The miss is largest around {{most_hour}}, but the four hours from 18:00 to 22:00 hold {{evening_value}} of the value in {{evening_hours}} of the time.
   That is the first place to test an extra forecast update. In winter, mornings from {{winter_block}} are just as expensive.
2. **Start with offshore wind.** Its forecast is off by {{off_err}}, against {{on_err}} for onshore wind and {{sol_err}} for solar. It makes {{off_out}} of the output and {{off_share}} of the error.
3. **Report negative-price hours separately.** Output then falls below forecast {{neg_below}} of the time, by {{neg_gwh}} GWh an hour on average. That pattern fits producers switching off
   on purpose, so it should not count against the forecasters.

![Average miss and its value by hour of day](results/error_by_hour.png)

| Year | Wind and solar output | Average miss | Value at day-ahead prices | Hours with negative prices |
|---|---|---|---|---|
| 2023 | {{t23}} TWh | {{e23}} | €{{v23}}m | {{neg23}} |
| 2024 | {{t24}} TWh | {{e24}} | €{{v24}}m | {{neg24}} |
| 2025 | {{t25}} TWh | {{e25}} | €{{v25}}m | {{neg25}} |

## Power BI report

[![First page of the Power BI report with different filters; over three years the wind and solar forecast is off by 7.1% of output, worth €1,166m a year](docs/powerbi-demo.gif)](docs/powerbi-1.png)

Open `powerbi/report/PowerForecast.pbix` in Power BI Desktop: the data is inside. To use the project version, open `powerbi/report/PowerForecast.pbip`, set the `DataFolder` parameter to your local `powerbi/data/` folder and refresh.

More pages: [time of day](docs/powerbi-2.png), [technology and negative prices](docs/powerbi-3.png). Model, measures and checks: [`powerbi/`](powerbi/MODEL.md), [notes](powerbi/REPORT_NOTES.md).

## Data model

```mermaid
erDiagram
    dim_date ||--o{ dim_hour : "has 23, 24 or 25"
    dim_hour ||--o{ fct_generation : ""
    dim_technology ||--o{ fct_generation : ""
    dim_hour ||--|| fct_system_hour : ""
    fct_generation { timestamp hour_utc FK
                     varchar technology_key FK
                     double forecast_mwh
                     double actual_mwh
                     double error_mwh }
    fct_system_hour { timestamp hour_utc PK
                      double net_error_mwh
                      double price_eur_mwh
                      double error_value_eur }
```

## Queries worth reading

- **[error_by_hour.sql](models/analysis/error_by_hour.sql)** ranks each hour twice, by size of the miss and by its value. The two rankings disagree, and that is the finding.
- **[berlin_offset.sql](macros/berlin_offset.sql)** turns UTC into German clock time, so days with 23 and 25 hours are handled correctly.
- **[negative_price_hours.sql](models/analysis/negative_price_hours.sql)** tests whether "forecast error" is really an error when prices are below zero.

```sql
sum(abs(error_mwh)) / sum(actual_mwh) as weighted_error   -- quiet night hours cannot distort it
```

## How it was checked

- **Against the regulator:** negative-price hours (457 and 573) and hours above €300 (41 and 40) for 2024 and 2025 equal the
  [published figures](https://www.bundesnetzagentur.de/SharedDocs/Pressemitteilungen/EN/2026/20260104_SMARD.html) exactly. Yearly output is within {{gap}}; SMARD revises it after publication.
- **Clock changes:** each year has exactly one 23-hour and one 25-hour day, and all {{hours}} hours match a separate time zone library.
- **Broken on purpose:** `scripts/negative_control.sh` doubles one day of data and removes the clock change. The tests fail both times.

## Limits

- **The value is an approximation.** It is the net missed energy times the day-ahead price, whether output was too high or too low. Real imbalance prices differ, and traders correct part of
  the miss during the day.
- The forecast is published by 18:00 the day before, after the day-ahead auction. It is not the forecast each trader used.
- The evening peak depends on how value is counted, and hours lie close together. Counting only missing energy, the top hours are {{short_hours}}.
- Wind and solar errors are netted within an hour. Errors of single plants or regions are larger.
- Output covers power fed into the public grid, not solar power used at home.
- Switching off at negative prices is my reading of the pattern. The data does not state the reason.

## Run it

```bash
python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt && uv tool install dbt-oss==2.0.15
python scripts/download.py                                    # about 1,100 small files, saved as one 0.7 MB file
dbt build --profiles-dir . && python scripts/report.py
```

## Data and licence

Source: **Bundesnetzagentur | SMARD.de**, [CC BY 4.0](https://www.smard.de/home/datennutzung), hourly series for 2023 to 2025. Changes: series joined, errors and values calculated.
`data/sample` holds two months for the automated tests. Code: MIT.

Independent portfolio project by Kateryna Ipek. It is not affiliated with the Bundesnetzagentur and uses no employer's data or systems.
