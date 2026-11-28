# AI Data Center Power Use vs. Industry Growth

**Author:** Advait Kataria · DATA 3101, Fall 2026

This project asks: **as AI data centres used more power after 2022, did Canadian industries that use a lot of AI grow faster than industries that use little AI?**

## Results

![GDP growth by AI use (top) and estimated electricity used by AI data centres (bottom), 2016 to 2026](images/gdp_vs_ai_datacenter_power.png)

AI data centre electricity rose from about 0.4 TWh in 2022 to 34 TWh in 2025. High-AI industries grew faster than low-AI industries after 2022, but by about the same margin as before the pandemic. So this data shows no clear sign that the AI boom boosted their growth.

**Limits:** This shows patterns, not cause and effect. Only a few years have passed since 2022, AI use was measured once (2026), electricity is estimated from power capacity, the data centres are mostly in the US, and 2026 is a partial year.

## How to run it

1. Download or clone this repository.
2. Open `Final-Project-Advait-Kataria.Rproj` in RStudio.
3. Install the packages if needed: `install.packages(c("tidyverse", "cowplot"))`
4. Open `script/clean_data_script.R` and click **Source**. This makes `data/clean/industry_gdp_ai_power_by_year.csv`.
5. Open `script/data_visualization_script.R` and click **Source**. This makes the graph in `images/`.

## Folders

- `data/raw/`: raw data, unchanged, one folder per source
- `data/clean/`: the cleaned data
- `script/`: the cleaning and graph scripts
- `images/`: the graph
- `data_dictionary.md`: what each column in the cleaned data means
- `DataAuditTemplate.md`: the Part 2 data audit
- `log/AI-log.md`: how AI was used

## Ethics statement

The data doesn't describe any individual people, and all three sources are open data. This project only counts electricity, not other costs like water use or effects on nearby communities, and the electricity numbers are estimates. Please don't use the results without their limits. If you reuse the data, credit Epoch AI and Statistics Canada. The code is under the MIT licence and the cleaned data under CC BY 4.0.

## Use of AI

I used Claude (Anthropic) to help write the scripts, and visualize the data. I reviewed all of it. See `log/AI-log.md`.

## Data sources

- **Epoch AI, AI data centers:** estimated power capacity of 96 large AI data centres over time, from satellite images and public documents. Downloaded November 5, 2026 from [epoch.ai](https://epoch.ai/data/ai-data-centers). CC BY 4.0.
- **Statistics Canada Table 36-10-0434-01:** monthly GDP for each industry in Canada. Downloaded as a full-table CSV from the [table page](https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=3610043401). Statistics Canada Open Licence.
- **Statistics Canada Table 33-10-1167-01:** percentage of businesses in each industry that used AI in 2026. Downloaded as a full-table CSV from the [table page](https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=3310116701) on November 5, 2026. Statistics Canada Open Licence.

**How they connect:** The two StatCan tables are joined on industry code, because some industry names don't match. Industries missing from the AI survey were left out. All three sources were turned into yearly values and joined on year. Epoch's data centers are mostly in the US, while the other two sources are for Canada.