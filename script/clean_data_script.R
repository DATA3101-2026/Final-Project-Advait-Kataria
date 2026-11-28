#Packages 

library(tidyverse)

# The day I downloaded the Epoch AI files. Records dated after this are
# Epoch's predictions of future construction, not observations, so I remove them.
epoch_download_date <- as.Date("2026-11-05")

# Epoch gives power CAPACITY (the most a site can draw), not electricity used.
# Epoch's documentation says AI data centers usually run at 60% to 80% of
# capacity. I use the middle (70%) as my estimate, and 60% and 80% as a range.
utilization_mid <- 0.70
utilization_low <- 0.60
utilization_high <- 0.80
hours_per_year <- 365 * 24 # 8760 hours

# First year of GDP in the clean data. Gives six "before" years
first_year <- 2016

# First year with data center values. Epoch's first record is December 2018,
# so 2019 is the first full year. Earlier years are left as NA.
first_dc_year <- 2019

# First year counted as "after" the AI boom.
boom_year <- 2022

# GDP is shown as an index where 2019 = 100. 2019 is the last full year before
# the COVID-19 pandemic, so the 2020 drop doesn't distort the starting point.
index_base_year <- 2019


# 1. Statistics Canada: AI use by industry
# Used to label each industry as high, middle or low-AI.

ai_raw <- read_csv("data/raw/statcan_AI_use_by_industry/33101167.csv",
                   show_col_types = FALSE
)

ai_use <- ai_raw |>
  rename(ai_answer = `Use of artificial intelligence (AI) by businesses or organizations in producing goods or delivering services over the last 12 months`) |>
  filter(
    GEO == "Canada", # national values only, not provinces
    ai_answer == "Yes, business used AI for producing goods or delivering services over the last 12 months",
    # Industry rows are the only rows with a NAICS code in square brackets,
    # e.g. "Finance and insurance [52]". This drops the other business
    # characteristics (size, age, ownership groups), which I don't use.
    grepl("[", `Business characteristics`, fixed = TRUE)
  ) |>
  mutate(
    # Split "Finance and insurance [52]" into the name and the code "52".
    # ".*\\[" means "everything up to and including the [".
    naics_code = gsub(".*\\[", "", `Business characteristics`),
    naics_code = gsub("]", "", naics_code, fixed = TRUE),
    industry = gsub(" \\[.*", "", `Business characteristics`)
  ) |>
  select(naics_code, industry, ai_use_pct = VALUE, ai_use_quality = STATUS)

# Check: the survey covers 16 industries.
stopifnot(nrow(ai_use) == 16)

# Split the 16 industries into groups by AI use: the 4 highest are "high",
# the 4 lowest are "low", and the 8 in between are "middle".
ai_use <- ai_use |>
  arrange(desc(ai_use_pct)) |> # highest AI use first
  mutate(ai_group = c(rep("high", 4), rep("middle", 8), rep("low", 4)))


# 2. Statistics Canada: GDP by industry

gdp_raw <- read_csv("data/raw/statcan_GDP/36100434.csv", show_col_types = FALSE)

gdp_monthly <- gdp_raw |>
  rename(industry_label = `North American Industry Classification System (NAICS)`) |>
  # The table repeats every industry and month several times, with different
  # adjustments. I keep one version:
  #   - seasonally adjusted (removes normal ups and downs within a year)
  #   - chained 2017 dollars (removes inflation, so it shows real growth)
  filter(
    `Seasonal adjustment` == "Seasonally adjusted at annual rates",
    Prices == "Chained (2017) dollars"
  ) |>
  mutate(
    naics_code = gsub(".*\\[", "", industry_label), # same code split as above
    naics_code = gsub("]", "", naics_code, fixed = TRUE),
    date = as.Date(paste0(REF_DATE, "-01")), # "2019-01" becomes 2019-01-01
    year = year(date)
  ) |>
  # Keep only the 16 industries that have an AI-use value.
  # I match on the NAICS code, not the name, because the two StatCan tables
  # name a few industries slightly differently.
  filter(naics_code %in% ai_use$naics_code, year >= first_year) |>
  select(naics_code, date, year, VALUE)

# Checks: all 16 industries were found, and there is only one value per
# industry per month.
stopifnot(length(unique(gdp_monthly$naics_code)) == 16)
stopifnot(nrow(gdp_monthly) == nrow(distinct(gdp_monthly, naics_code, date)))

# One GDP value per industry per year. The monthly values are already "at
# annual rates", so the average of a year's months is that year's GDP.
gdp_yearly <- gdp_monthly |>
  filter(!is.na(VALUE)) |>
  group_by(naics_code, year) |>
  summarise(
    gdp_chained_millions = round(mean(VALUE), 1),
    gdp_months = n(), # fewer than 12 means the year isn't finished yet
    .groups = "drop"
  )

# Turn GDP into an index (2019 = 100) for each industry separately.
# Chained dollars can't be added up across industries, so I compare each
# industry with its own 2019 level and average the indexes later, in the graph.
gdp_yearly <- gdp_yearly |>
  group_by(naics_code) |>
  mutate(
    gdp_index_2019 = round(100 * gdp_chained_millions /
                             gdp_chained_millions[year == index_base_year], 2)
  ) |>
  ungroup()


# 3. Epoch AI: AI data center power by year

epoch_raw <- read_csv("data/raw/epoch_data_centers/data_center_timelines.csv",
                      show_col_types = FALSE
)

epoch <- epoch_raw |>
  # "Power (MW)" is total power, including cooling. I use it instead of
  # "IT power (MW)" (computers only) because cooling is part of the resource cost.
  select(site = `Data center`, date = Date, power_mw = `Power (MW)`) |>
  filter(date <= epoch_download_date) |> # remove future projections
  mutate(year = year(date))

# Each site has a few dated snapshots, from when Epoch checked it.
# Step 1: keep each site's latest snapshot in each year.
site_year <- epoch |>
  group_by(site, year) |>
  slice_max(date) |>
  ungroup()

# Step 2: some sites have no snapshot in some years. complete() adds a row for
# every site in every year, and fill() copies the last known power value
# down into those empty years. Years before a site's first snapshot stay
# empty, so they are set to 0 (the site wasn't built yet).
last_year <- year(epoch_download_date)

site_year <- site_year |>
  complete(site, year = min(year):last_year) |>
  group_by(site) |>
  arrange(year) |>
  fill(power_mw) |>
  ungroup() |>
  mutate(power_mw = replace_na(power_mw, 0))

# Step 3: add up all sites for each year.
dc_yearly <- site_year |>
  group_by(year) |>
  summarise(
    dc_sites_operating = sum(power_mw > 0), # sites drawing any power
    dc_power_mw_yearend = round(sum(power_mw), 1),
    .groups = "drop"
  ) |>
  arrange(year) |>
  mutate(
    # Average capacity during the year = average of last year's end and this
    # year's end. For the download year, "end" means the download date.
    dc_power_mw_avg = (lag(dc_power_mw_yearend) + dc_power_mw_yearend) / 2,
    # Estimated electricity used: average MW x hours in a year x share used
    # gives megawatt-hours (MWh); dividing by 1,000,000 gives terawatt-hours.
    dc_energy_twh_est = round(dc_power_mw_avg * hours_per_year * utilization_mid / 1e6, 3),
    dc_energy_twh_low = round(dc_power_mw_avg * hours_per_year * utilization_low / 1e6, 3),
    dc_energy_twh_high = round(dc_power_mw_avg * hours_per_year * utilization_high / 1e6, 3),
    # The date each year's total refers to.
    dc_snapshot_date = if_else(year == last_year,
                               epoch_download_date,
                               as.Date(paste0(year, "-12-31"))
    )
  ) |>
  filter(year >= first_dc_year)


# 4. Join the three sources and save

clean <- gdp_yearly |>
  left_join(ai_use, by = "naics_code") |> # adds AI use and group to every year
  left_join(dc_yearly, by = "year") |> # adds data center power (NA before 2019)
  mutate(period = if_else(year >= boom_year, "after", "before")) |>
  select(
    year, period, naics_code, industry, ai_use_pct, ai_use_quality, ai_group,
    gdp_chained_millions, gdp_months, gdp_index_2019,
    dc_snapshot_date, dc_sites_operating, dc_power_mw_yearend, dc_power_mw_avg,
    dc_energy_twh_est, dc_energy_twh_low, dc_energy_twh_high
  ) |>
  arrange(year, naics_code)

dir.create("data/clean", showWarnings = FALSE)
write_csv(clean, "data/clean/industry_gdp_ai_power_by_year.csv")

print(paste("Saved data/clean/industry_gdp_ai_power_by_year.csv with", nrow(clean), "rows"))