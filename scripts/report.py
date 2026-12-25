"""Exports results from the dbt database, draws the chart, fills README.md and writes the Power BI hand-over tables."""
import json, os
import duckdb
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

con = duckdb.connect(os.environ.get("POWER_DB", "power.duckdb"), read_only=True)


def rows(sql):
    cur = con.execute(sql)
    names = [c[0] for c in cur.description]
    return [dict(zip(names, (float(v) if type(v).__name__ == "Decimal" else v for v in r))) for r in cur.fetchall()]


evening = "local_hour between 18 and 21"
r = {
    "hours": rows("select count(*) as n from fct_system_hour")[0]["n"],
    "overall": rows("""select sum(abs_error_mwh) / sum(actual_mwh) as weighted_error, avg(abs_error_mwh) as avg_error_mwh,
        sum(error_value_eur) / 1e6 / (select count(distinct year) from dim_date) as error_value_eur_m_per_year from fct_system_hour""")[0],
    "years": rows("select * from yearly_summary order by year"),
    "technology_years": rows("select * from error_by_technology order by year, technology"),
    "technology": rows("select * from error_share_by_technology order by technology"),
    "by_hour": rows("select * from error_by_hour order by local_hour"),
    "season_blocks_top": rows("select * from error_by_season_block order by value_rank limit 5"),
    "evening": rows(f"""select sum(error_value_eur) filter (where {evening}) / sum(error_value_eur) as share_of_value,
        sum(abs_error_mwh) filter (where {evening}) / sum(abs_error_mwh) as share_of_energy,
        count(*) filter (where {evening}) / count(*) as share_of_hours from fct_system_hour""")[0],
    "negative_prices": rows("select * from negative_price_hours order by is_negative_price"),
    "published_check": rows("select * from check_against_published order by year, measure"),
}
os.makedirs("results", exist_ok=True)
json.dump(r, open("results/summary.json", "w"), indent=2, default=str)

# Chart: size of the miss and its value, by hour of day
INK, SOFT, GRID, BASE, BLUE, PALE = "#191919", "#666666", "#e7e7e7", "#c2c2c2", "#257de0", "#9dc8f7"
plt.rcParams.update({"font.family": ["Helvetica Neue", "Arial", "DejaVu Sans"], "font.size": 12, "text.color": INK})
hours = r["by_hour"]
fig, axes = plt.subplots(2, 1, figsize=(10, 6.4), dpi=160, sharex=True)
panels = [("avg_error_mwh", 1e3, "Average miss, GWh per hour", "{:.1f}", "error_rank", 3), ("error_value_eur_per_year", 1e6, "Value of the miss at day-ahead prices, million euros per year", "{:.0f}", "value_rank", 4)]
for ax, (key, unit, label, f, rank, top) in zip(axes, panels):
    v = [h[key] / unit for h in hours]
    ax.bar(range(len(v)), v, width=0.62, color=[BLUE if h[rank] <= top else PALE for h in hours])
    ax.set_ylim(0, max(v) * 1.22)
    ax.set_title(label, loc="left", fontsize=12, color=SOFT, pad=8)
    best = v.index(max(v))
    ax.text(best, v[best] + max(v) * 0.03, f.format(v[best]), ha="center", weight="bold")
    ax.yaxis.set_major_locator(plt.MaxNLocator(3)); ax.grid(axis="y", color=GRID, lw=0.8); ax.set_axisbelow(True)
    ax.tick_params(colors=SOFT, length=0); ax.margins(x=0.01)
    for s in ("top", "right", "left"):
        ax.spines[s].set_visible(False)
    ax.spines["bottom"].set_color(BASE)
axes[1].set_xticks(range(0, 24, 3), [f"{h:02d}:00" for h in range(0, 24, 3)])
fig.text(0.05, 0.965, "The miss is largest at midday, but worth most in the evening", size=17, weight="bold", va="top")
fig.text(0.05, 0.915, "Wind and solar in Germany, 2023 to 2025, by hour of day (German time). Dark bars: the highest hours.", color=SOFT, va="top")
fig.text(0.05, 0.02, "Source: Bundesnetzagentur | SMARD.de (CC BY 4.0). Own calculation.", color=SOFT, size=10)
fig.subplots_adjust(left=0.06, right=0.97, top=0.82, bottom=0.10, hspace=0.32)
fig.savefig("results/error_by_hour.png")

if os.environ.get("SKIP_README"):
    print("results written")
    raise SystemExit

# Power BI hand-over: small star schema and the answer key
os.makedirs("powerbi/data", exist_ok=True)
exports = {
    "Date": "select * from dim_date order by date",
    "Time of Day": "select * from dim_time_of_day order by local_hour",
    "Technology": "select * from dim_technology",
    "Generation": """select g.hour_utc, h.date, h.local_hour, g.technology_key, g.forecast_mwh, g.actual_mwh, g.error_mwh, abs(g.error_mwh) as abs_error_mwh
        from fct_generation g join dim_hour h using (hour_utc) order by g.technology_key, g.hour_utc""",
    "System Hour": """select hour_utc, date, local_hour, forecast_mwh, actual_mwh, net_error_mwh, abs_error_mwh, price_eur_mwh, is_negative_price,
        error_value_eur from fct_system_hour order by hour_utc""",
}
for name, sql in exports.items():
    con.execute(f"copy ({sql}) to 'powerbi/data/{name}.parquet' (format parquet, compression zstd)")
expected = {e.pop("filter_name"): e for e in rows("select * from powerbi_expected")}
json.dump(expected, open("powerbi/expected.json", "w"), indent=2)

p = lambda v, d=0: f"{100 * v:.{d}f}%"
tech = {t["technology"]: t for t in r["technology"]}
year = {y["year"]: y for y in r["years"]}
neg = r["negative_prices"][1]
top = min(hours, key=lambda h: h["value_rank"])
most = min(hours, key=lambda h: h["error_rank"])
pub = {(c["year"], c["measure"]): c for c in r["published_check"]}
gap = max(abs(c["gap"]) for c in r["published_check"])
values = {
    "error": p(r["overall"]["weighted_error"], 1), "value": f"{r['overall']['error_value_eur_m_per_year'] / 1e3:.1f}", "top_hour": f"{top['local_hour']}:00",
    "top_hour_end": f"{top['local_hour'] + 1}:00", "most_hour": f"{most['local_hour']}:00", "evening_value": p(r["evening"]["share_of_value"]),
    "evening_hours": p(r["evening"]["share_of_hours"]), "off_err": p(tech["Offshore wind"]["weighted_error"]), "on_err": p(tech["Onshore wind"]["weighted_error"]),
    "sol_err": p(tech["Solar"]["weighted_error"]), "off_out": p(tech["Offshore wind"]["share_of_output"]), "off_share": p(tech["Offshore wind"]["share_of_error"]),
    "neg_below": p(neg["share_below_forecast"]), "neg_gwh": f"{-neg['avg_net_error_mwh'] / 1e3:.1f}", "neg_error_share": p(neg["share_of_all_error"]),
    "neg23": year[2023]["negative_price_hours"], "neg24": year[2024]["negative_price_hours"], "neg25": year[2025]["negative_price_hours"], "gap": p(gap, 1),
    "e23": p(year[2023]["weighted_error"], 1), "e24": p(year[2024]["weighted_error"], 1), "e25": p(year[2025]["weighted_error"], 1),
    "v23": f"{year[2023]['error_value_eur_m']:,.0f}", "v24": f"{year[2024]['error_value_eur_m']:,.0f}", "v25": f"{year[2025]['error_value_eur_m']:,.0f}",
    "t23": f"{year[2023]['actual_twh']:.0f}", "t24": f"{year[2024]['actual_twh']:.0f}", "t25": f"{year[2025]['actual_twh']:.0f}", "hours": f"{r['hours']:,}",
    "short_hours": ", ".join(f"{h['local_hour']}:00" for h in sorted(hours, key=lambda h: h["shortfall_value_rank"])[:3]),
    "winter_block": r["season_blocks_top"][0]["time_block"].replace("-", ":00 to ") + ":00",
}
assert r["season_blocks_top"][0]["season"] == "Winter"
values = {k: int(v) if isinstance(v, float) else v for k, v in values.items()}
text = open("README.template.md").read()
for k, v in values.items():
    text = text.replace("{{" + k + "}}", str(v))
assert "{{" not in text, "unfilled number in README"
open("README.md", "w").write(text)
print("results written")
