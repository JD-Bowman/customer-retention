set.seed(6418)

# 1. Extract PC1 and PC2 scores into a matrix for clustering
pc_scores <- as.data.frame(pca_result$x[, 1:2])

# Attach PC scores back to demographics for downstream profiling
demographics <- demographics |>
  mutate(
    PC1 = pca_result$x[, 1],
    PC2 = pca_result$x[, 2]
  ) 

# 2. Evaluate optimal k (Elbow Method & Silhouette Method)
p_elbow <- fviz_nbclust(pc_scores, kmeans, method = "wss") +
  labs(title = "Elbow Method for Optimal k")

p_silhouette <- fviz_nbclust(pc_scores, kmeans, method = "silhouette") +
  labs(title = "Silhouette Method for Optimal k")

# Display diagnostic plots
print(p_elbow)
print(p_silhouette)

ggsave("kmeans_elbow.png", plot = p_elbow, width = 8, height = 5, dpi = 300)
ggsave("kmeans_silhouette.png", plot = p_silhouette, width = 8, height = 5, dpi = 300)

# 3. Fit k-means clustering (e.g., k = 4 segments)
# Note: nstart = 25 ensures stability across random initializations
k4_model <- kmeans(pc_scores, centers = 4, nstart = 25)

# Add cluster assignments to demographics
demographics <- demographics |>
  mutate(cluster = factor(k4_model$cluster))

# 4. Visualize Clusters in PC Space
p_cluster_plot <- fviz_cluster(
  k4_model, 
  data = pc_scores,
  geom = "point",
  ellipse.type = "convex",
  ggtheme = theme_minimal()
) +
  labs(
    title = "Customer Segments in Principal Component Space",
    subtitle = "k-means (k = 4) on PC1 and PC2",
    x = "PC1",
    y = "PC2"
  )

print(p_cluster_plot)