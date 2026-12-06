library(tidyverse)

# 1. Select the 5 continuous behavioral features
behavioral_features <- demographics |>
  select(recency, frequency, total_spent, product_diversity, category_count)

# 2. Run PCA with centering and scaling (scale. = TRUE is essential!)
pca_result <- prcomp(behavioral_features, center = TRUE, scale. = TRUE)

# 3. Inspect variance explained by each principal component
cat("=== Summary of Principal Components ===\n")
summary(pca_result)

# 4. Inspect feature loadings (rotation matrix)
cat("\n=== Component Loadings (Rotation) ===\n")
print(round(pca_result$rotation, 3))

*# 5. Base R Scree Plot
screeplot(pca_result, type = "lines", main = "Scree Plot of Behavioral Features")