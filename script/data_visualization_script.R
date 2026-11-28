# Makes a two-panel figure from the cleaned data:
#   A : benefit side, GDP growth of high-, middle- and low-AI industries
#   B : cost side, estimated electricity used by AI data centers

library(tidyverse)
library(cowplot)

clean <- read_csv("data/clean/industry_gdp_ai_power_by_year.csv", show_col_types = FALSE)

# Panel A data: average GDP index of the industries in each group, per year
gdp_groups <- clean |>
  group_by(year, ai_group) |>
  summarise(gdp_index = mean(gdp_index_2019), .groups = "drop")

# Panel B data: one row per year (data center values repeat for every industry)
dc <- clean |>
  distinct(year, dc_energy_twh_est, dc_energy_twh_low, dc_energy_twh_high) |>
  filter(!is.na(dc_energy_twh_est))

# Panel A: benefit side
gdp_plot <- ggplot(gdp_groups, aes(x = year, y = gdp_index, colour = ai_group)) +
  geom_line(linewidth = 1) +
  geom_point() +
  geom_vline(xintercept = 2021.5, linetype = "dashed") + # start of the AI boom
  scale_colour_manual(
    values = c(high = "#257de0", middle = "grey60", low = "#f47230"),
    breaks = c("high", "middle", "low")
  ) +
  scale_x_continuous(breaks = 2016:2026, limits = c(2015.5, 2026.5)) +
  labs(
    title = "GDP growth of industries by AI use (2019 = 100)",
    subtitle = "Dashed line: start of the AI boom (2022)",
    x = "Year", y = "GDP index (2019 = 100)", colour = "AI use"
  ) +
  theme_minimal() +
  theme(legend.position = "top") # legend on top keeps both panels the same width

# Panel B: cost side
dc_plot <- ggplot(dc, aes(x = year, y = dc_energy_twh_est)) +
  geom_col(fill = "#6a4ce2") +
  # whiskers: estimate at 60% and 80% of capacity instead of 70%
  geom_errorbar(aes(ymin = dc_energy_twh_low, ymax = dc_energy_twh_high), width = 0.2) +
  geom_vline(xintercept = 2021.5, linetype = "dashed") +
  scale_x_continuous(breaks = 2016:2026, limits = c(2015.5, 2026.5)) +
  labs(
    title = "Estimated electricity used by AI data centers",
    subtitle = "At 70% of power capacity; whiskers show 60% to 80%",
    x = "Year", y = "Electricity (TWh)",
    caption = "2026 is a partial year. Sources: Statistics Canada (Tables 36-10-0434-01, 33-10-1167-01); Epoch AI (AI data centers)."
  ) +
  theme_minimal()

# Combine and save
figure <- plot_grid(gdp_plot, dc_plot, ncol = 1, align = "v", labels = c("A", "B"))
ggsave("images/gdp_vs_ai_datacenter_power.png", figure, width = 9, height = 9, dpi = 300, bg = "white")