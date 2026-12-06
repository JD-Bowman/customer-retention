# Load products dictionary
data("products")

# 1. Summarize behavioral metrics for ALL households during observation period (Jan-Sept)
behavioral_summary <- observation_period_transactions |>
  left_join(products, by = "product_id") |>
  group_by(household_id) |>
  summarize(
    recency           = as.numeric(ymd("2017-10-01") - as.Date(max(transaction_timestamp))),
    frequency         = n_distinct(basket_id),
    total_spent       = sum(sales_value, na.rm = TRUE),
    product_diversity = n_distinct(product_id),
    category_count    = n_distinct(product_category, na.rm = TRUE),
    .groups = "drop"
   ) |>
  mutate(
    avg_basket = total_spent / frequency,
    # Define binary retention outcome based on holdout period (Oct-Dec)
    retained   = if_else(household_id %in% holdout_period_transactions$household_id, 1, 0)
  )

# 2. Run PCA on the 5 continuous behavioral features across all ~2,500 households
pca_matrix <- behavioral_summary |>
  select(recency, frequency, total_spent, product_diversity, category_count)

pca_fit <- prcomp(pca_matrix, center = TRUE, scale. = TRUE)

# Attach PC1 and PC2 back to the dataset
full_customer_dataset <- behavioral_summary |>
  mutate(
    PC1 = pca_fit$x[, 1],
    PC2 = pca_fit$x[, 2]
  )

# 3. Join ONLY raw demographic descriptors (prevents .x / .y duplication)
raw_demographics <- demographics |>
  select(household_id, age, income, home_ownership, household_size)

full_customer_dataset <- full_customer_dataset |>
  left_join(raw_demographics, by = "household_id")

# 4. Apply the Reference Level Trick:
# Convert NAs to "Unknown" and force "Unknown" to be level 1 (the baseline reference level)
full_customer_dataset <- full_customer_dataset |>
  mutate(
    income_desc    = fct_relevel(factor(replace_na(as.character(income), "Unknown")), "Unknown"),
    age_desc       = fct_relevel(factor(replace_na(as.character(age), "Unknown")), "Unknown"),
    homeowner_desc = fct_relevel(factor(replace_na(as.character(home_ownership), "Unknown")), "Unknown")
  )

# 5. Fit Logistic Regression Model on ALL ~2,500 households
model_full <- glm(
  retained ~ PC1 + PC2 + income_desc + age_desc,
  data = full_customer_dataset,
  family = binomial
)

# Inspect model coefficients and summary
summary(model_full)
