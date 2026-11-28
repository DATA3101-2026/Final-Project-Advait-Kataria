# Data dictionary

Describes `data/clean/industry_gdp_ai_power_by_year.csv`, made by `script/clean_data_script.R`.

| Variable | Description | Type | Units | Permitted values | Missing values | Source |
|---|---|---|---|---|---|---|
| `year` | Calendar year of the row | Numeric | Year | 2016 to 2026 | None | StatCan |
| `period` | Before or after the start of the AI boom (2022) | Character | None | "before", "after" | None | Derived from year |
| `naics_code` | Industry code, used to join the two StatCan tables | Character | None | 16 codes, e.g. "52", "31-33" | None | StatCan 33-10-1167-01 and 36-10-0434-01 |
| `industry` | Industry name | Character | None | 16 industry names | None | StatCan 33-10-1167-01 |
| `ai_use_pct` | % of businesses in the industry that used AI in the past 12 months | Numeric | Percent | 4.5 to 42.3 | None | StatCan 33-10-1167-01 |
| `ai_use_quality` | StatCan's quality rating for ai_use_pct | Character | None | A (excellent), B (very good), C (good) | None | StatCan 33-10-1167-01 |
| `ai_group` | Group by AI use: top 4 industries = high, bottom 4 = low, the other 8 = middle | Character | None | "high", "middle", "low" | None | Derived from ai_use_pct |
| `gdp_chained_millions` | Industry GDP for the year (average of monthly values, seasonally adjusted, inflation removed) | Numeric | Millions of chained 2017 dollars | 10,654.0 to 311,451.6 | None | StatCan 36-10-0434-01 |
| `gdp_months` | Number of months averaged for that year's GDP | Numeric | Months | 8 to 12 (8 = 2026, January to August) | None | Derived |
| `gdp_index_2019` | Industry GDP compared with its own 2019 GDP (100 = same as 2019) | Numeric | None (index) | 63.74 to 128.91 | None | Derived from gdp_chained_millions |
| `dc_snapshot_date` | Date the data centre totals refer to | Date | YYYY-MM-DD | 2019-12-31 to 2026-11-05 | NA for 2016 to 2018 (no Epoch data yet) | Derived |
| `dc_sites_operating` | Number of tracked AI data centres drawing power | Numeric | Data centres | 0 to 76 | NA for 2016 to 2018 | Epoch AI timelines |
| `dc_power_mw_yearend` | Total power capacity of tracked AI data centres, including cooling, at the snapshot date (future projections removed) | Numeric | Megawatts (MW) | 0 to 19,439.8 | NA for 2016 to 2018 | Epoch AI timelines |
| `dc_power_mw_avg` | Average capacity during the year | Numeric | Megawatts (MW) | 0 to 14,031.45 | NA for 2016 to 2018 | Derived |
| `dc_energy_twh_est` | Estimated electricity used: average capacity × 8,760 hours × 70% | Numeric | Terawatt-hours per year | 0 to 86.041 | NA for 2016 to 2018 | Derived |
| `dc_energy_twh_low` | Same estimate at 60% of capacity | Numeric | TWh per year | 0 to 73.749 | NA for 2016 to 2018 | Derived |
| `dc_energy_twh_high` | Same estimate at 80% of capacity | Numeric | TWh per year | 0 to 98.332 | NA for 2016 to 2018 | Derived |