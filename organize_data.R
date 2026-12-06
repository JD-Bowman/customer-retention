library(completejourney)
library(tidyverse)
library(tidymodels)
library(factoextra)

data(demographics)
data(transactions_sample)
data(products)

observation_period_transactions <- transactions_sample |>
  filter(transaction_timestamp < ymd("2017-10-01"))

holdout_period_transactions <- transactions_sample |>
  filter(transaction_timestamp >= ymd("2017-10-01"))

# recency = number of days since last purchase
# frequency = number of purchases
# total_spent = total amount of money spent
demographics <- completejourney::demographics |>
  left_join(
    observation_period_transactions |>
      left_join(products, by = "product_id") |>
      group_by(household_id) |>
      summarize(
        recency           = as.numeric(ymd("2017-10-01") - as.Date(max(transaction_timestamp))),
        frequency         = n_distinct(basket_id),
        total_spent       = sum(sales_value, na.rm = TRUE),
        product_diversity = n_distinct(product_id),
        category_count    = n_distinct(product_category, na.rm = TRUE)
      ),
    by = "household_id"
  ) |>
  mutate(
    avg_basket = total_spent / frequency,
    retained = if_else(household_id %in% holdout_period_transactions$household_id, 1, 0)
  )
