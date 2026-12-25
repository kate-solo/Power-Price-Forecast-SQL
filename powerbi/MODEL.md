# Power BI model

Status: built and checked. The report is in [`report/`](report/), all 54 comparisons with `expected.json` match ([check_results.csv](check_results.csv)), and [REPORT_NOTES.md](REPORT_NOTES.md) lists what changed.

## Tables (`data/`, Parquet)

| Table | One row is | Key |
|---|---|---|
| Date | a day, 2023 to 2025 (mark as date table on `date`) | `date` |
| Time of Day | a clock hour, 0 to 23 | `local_hour` |
| Technology | onshore wind, offshore wind or solar | `technology_key` |
| Generation | an hour and technology: forecast, actual, error in MWh | `hour_utc` + `technology_key` |
| System Hour | an hour: net error of all three, price, value of the error | `hour_utc` |

## Relationships (all one-to-many, single direction, dimension filters fact)

| From (one) | To (many) |
|---|---|
| Date[date] | Generation[date] |
| Date[date] | System Hour[date] |
| Time of Day[local_hour] | Generation[local_hour] |
| Time of Day[local_hour] | System Hour[local_hour] |
| Technology[technology_key] | Generation[technology_key] |

Do not join Generation to System Hour. Technology does not filter System Hour, because the net error of an hour cannot be split by technology.
Keep `hour_utc` hidden: clock time repeats once a year in October, so it is not a key.
Sort `month_name` by `month_no` and `weekday` by `weekday_no`.

## Measures

| Measure | Business meaning | DAX draft |
|---|---|---|
| Actual TWh | Energy produced | `DIVIDE(SUM(Generation[actual_mwh]), 1e6)` |
| Forecast TWh | Energy forecast the day before | `DIVIDE(SUM(Generation[forecast_mwh]), 1e6)` |
| Technology Error % | Average miss of each technology, weighted by output | `DIVIDE(SUM(Generation[abs_error_mwh]), SUM(Generation[actual_mwh]))` |
| Bias % | Whether output runs above (+) or below (-) forecast | `DIVIDE(SUM(Generation[error_mwh]), SUM(Generation[actual_mwh]))` |
| Net Error % | Average miss of wind and solar together (the headline) | `DIVIDE(SUM('System Hour'[abs_error_mwh]), SUM('System Hour'[actual_mwh]))` |
| Error Value EUR m | Missed energy at the day-ahead price, million euros | `DIVIDE(SUM('System Hour'[error_value_eur]), 1e6)` |
| Average Price EUR/MWh | Plain average of hourly prices | `AVERAGE('System Hour'[price_eur_mwh])` |
| Negative Price Hours | Hours with a price below zero | `CALCULATE(COUNTROWS('System Hour'), 'System Hour'[is_negative_price] = TRUE())` |
| Below Forecast When Negative % | In those hours, how often output stayed below forecast | `DIVIDE(CALCULATE(COUNTROWS('System Hour'), 'System Hour'[is_negative_price] = TRUE(), 'System Hour'[net_error_mwh] < 0), [Negative Price Hours])` |

Format: percentages with one decimal, TWh and EUR m without decimals, price with two.

`Technology Error %` is higher than `Net Error %` because errors of wind and solar partly cancel out within an hour. Show both with their full names.

## Check

`expected.json` holds every measure in total and under five filters, calculated in SQL
([powerbi_expected.sql](../models/analysis/powerbi_expected.sql)). Each DAX result must match to four significant digits.
For `Technology = Solar` the System Hour measures are empty in the file on purpose: do not place them on a visual sliced by technology.
