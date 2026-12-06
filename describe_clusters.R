# Add cluster assignment as a categorical factor variable
demographics <- demographics |>
  mutate(
    cluster = factor(k4_model$cluster)
  )

# Verify customer distribution across clusters
demographics |> 
  count(cluster) |> 
  mutate(pct = round(n / sum(n) * 100, 1))

# Calculate average behavioral metrics per cluster
cluster_info <- demographics |>
  group_by(cluster) |>
  summarize(
    recency           = mean(recency, na.rm = TRUE),
    frequency         = mean(frequency, na.rm = TRUE),
    total_spent       = mean(total_spent, na.rm = TRUE),
    product_diversity = mean(product_diversity, na.rm = TRUE),
    category_count    = mean(category_count, na.rm = TRUE),
    avg_basket        = mean(avg_basket, na.rm = TRUE)
  )

print(cluster_info)
