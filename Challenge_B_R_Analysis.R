# NHS Step Up Career Challenge - Challenge B
# R analysis of longitudinal antidepressant prescribing data, England, Jan 2021 to Oct 2024.
#
# Data source: NHS BSA Open Data Portal, Prescription Cost Analysis (PCA) monthly data
# https://opendata.nhsbsa.net/dataset/prescription-cost-analysis-pca-monthly-data
#
# Mulualem, May 2026

library(dplyr)
library(ggplot2)
library(tidyr)
library(lubridate)
library(readr)

# ----------------------------------------------------------------------
# 1. LOAD DATA
# ----------------------------------------------------------------------
reg <- read_csv(paste0('https://raw.githubusercontent.com/nhsengland/Digdata/',
                       'main/BSA_ODP_PCA_REGIONAL_SUMMARY.csv'))
drug <- read_csv(paste0('https://raw.githubusercontent.com/nhsengland/Digdata/',
                        'main/BSA_ODP_PCA_REGIONAL_DRUG_SUMMARY.csv'))

reg  <- reg  %>% mutate(date = ymd(paste0(YEAR_MONTH, '01')))
drug <- drug %>% mutate(date = ymd(paste0(YEAR_MONTH, '01')))

cat('Regional rows:', nrow(reg),
    'from', as.character(min(reg$date)),
    'to', as.character(max(reg$date)), '\n')


# ----------------------------------------------------------------------
# 2. NATIONAL HEADLINE NUMBERS
# ----------------------------------------------------------------------
monthly <- reg %>%
  group_by(date) %>%
  summarise(items = sum(ITEMS), cost = sum(COST), .groups = 'drop')

first_items <- monthly$items[1]
last_items  <- monthly$items[nrow(monthly)]
cat('Jan 2021 items:', format(first_items, big.mark = ','), '\n')
cat('Oct 2024 items:', format(last_items,  big.mark = ','), '\n')
cat('Growth:',
    sprintf('%+.1f%%', (last_items / first_items - 1) * 100), '\n')

# Annual totals
yearly <- reg %>%
  mutate(year = year(date)) %>%
  group_by(year) %>%
  summarise(items_M = sum(ITEMS) / 1e6,
            cost_M  = sum(COST) / 1e6, .groups = 'drop')
print(yearly)


# ----------------------------------------------------------------------
# 3. TOP 10 DRUGS NATIONALLY
# ----------------------------------------------------------------------
top10 <- drug %>%
  group_by(BNF_CHEMICAL_SUBSTANCE) %>%
  summarise(items = sum(ITEMS), .groups = 'drop') %>%
  arrange(desc(items)) %>%
  head(10)
print(top10)


# ----------------------------------------------------------------------
# 4. REGIONAL VARIATION
# ----------------------------------------------------------------------
reg_growth <- reg %>%
  filter(REGION_NAME != 'UNIDENTIFIED') %>%
  group_by(REGION_NAME) %>%
  summarise(start = ITEMS[which.min(date)],
            end   = ITEMS[which.max(date)],
            growth_pct = (end / start - 1) * 100,
            .groups = 'drop') %>%
  arrange(desc(growth_pct))
print(reg_growth)


# ----------------------------------------------------------------------
# 5. FORECAST MODEL: linear trend + monthly seasonality
# ----------------------------------------------------------------------
mfit <- monthly %>%
  mutate(t = row_number(),
         month = factor(month(date)))

fit_items <- lm(items ~ t + month, data = mfit)
fit_cost  <- lm(cost  ~ t + month, data = mfit)
cat('\nItems R^2:', sprintf('%.3f', summary(fit_items)$r.squared), '\n')
cat('Cost  R^2:', sprintf('%.3f', summary(fit_cost)$r.squared),  '\n')

# Forecast next 6 months
fut <- tibble(date = seq.Date(ymd('2024-11-01'), by = 'month', length.out = 6)) %>%
  mutate(t = (max(mfit$t) + 1):(max(mfit$t) + 6),
         month = factor(month(date), levels = levels(mfit$month)))

fut <- fut %>%
  mutate(forecast_items = predict(fit_items, newdata = .),
         forecast_cost  = predict(fit_cost,  newdata = .))
print(fut)


# ----------------------------------------------------------------------
# 6. VISUALISATIONS
# ----------------------------------------------------------------------
nhs_blue <- '#005EB8'
nhs_red  <- '#DA291C'

# 6a. National trend with forecast
plot_actual <- monthly %>% mutate(type = 'Actual') %>%
  rename(value = items) %>%
  select(date, value, type)
plot_fc <- fut %>% mutate(type = 'Forecast') %>%
  rename(value = forecast_items) %>%
  select(date, value, type)

plot_df <- bind_rows(plot_actual, plot_fc)

p1 <- ggplot(plot_df, aes(date, value / 1e6, colour = type, linetype = type)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.6) +
  scale_colour_manual(values = c(Actual = nhs_blue, Forecast = nhs_red)) +
  scale_linetype_manual(values = c(Actual = 'solid', Forecast = 'dashed')) +
  labs(title = 'National antidepressant prescribing volume',
       y = 'Items (millions)', x = NULL, colour = NULL, linetype = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = 'bottom',
        plot.title = element_text(face = 'bold'))

ggsave('national_trend_R.png', p1, width = 10, height = 5, dpi = 150)

# 6b. Top 10 drugs bar chart
p2 <- ggplot(top10, aes(reorder(BNF_CHEMICAL_SUBSTANCE, items), items / 1e6)) +
  geom_col(fill = nhs_blue) +
  coord_flip() +
  labs(title = 'Top 10 antidepressants over the period',
       y = 'Items (millions)', x = NULL) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = 'bold'))

ggsave('top10_drugs_R.png', p2, width = 10, height = 5, dpi = 150)

cat('\nDone. Charts saved.\n')
