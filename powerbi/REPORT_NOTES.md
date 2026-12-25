# Report notes

**Checks**
- 9 of 9 measures match `expected.json` in all 6 filter contexts: 54 of 54 comparisons, to four significant digits, run as real DAX queries. Details: `check_results.csv`.
- Negative control: with the relationship from Date to System Hour switched off 15 of 54 comparisons fail; with forecast instead of actual output in Bias % 6 fail. Both undone, 0 fail.

**DAX changed**
- Net Error %, Error Value EUR m, Average Price EUR/MWh, Negative Price Hours and Below Forecast When Negative % are now blank when a technology is picked. The draft showed the all-technology figure there, although `expected.json` leaves it empty on purpose.

**Differences from MODEL.md and PAGES.md**
- All measures sit in the table Key Measures. Display measures (value per year, average miss, value per hour, peak hour, colours) and a two-row table Ring for the ring charts were added; they are not in `expected.json`.
- Overview shows Net Error % as a ring, adds the value per year next to the total, and has a heat map by season and year. Below zero has an extra chart of negative-price hours by year.
- Seasons are sorted from winter to autumn. The month chart adds up the chosen years. Charts by year and the season heat map always show all years, whatever the filter says.
- Clicking a technology does not filter the negative-price visuals, because those hours cannot be split by technology.

**Open it**
- `PowerForecast.pbip` is the project. Set the `DataFolder` parameter to your own `powerbi/data/` path (with a final backslash) and refresh.

**Not tested**
- Filters were tested by presetting Winter 2025, Summer 2024 and the year 2023, and reloading, not by mouse clicks.
- Screen reader reading order, Power BI Service, mobile layout, and versions of Power BI Desktop other than 2.161.
