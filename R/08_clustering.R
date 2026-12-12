# 08_clustering.R

# 1. Load Libraries

library(tidyverse)
library(cluster)


# 2. Load Cleaned Dataset

cleaned_data <- read.csv(
  "data/retail_clean.csv",
  stringsAsFactors = FALSE
)

cleaned_data <- janitor::clean_names(cleaned_data)


# 3. Select Clustering Variables

clustering_data <- cleaned_data %>%
  select(
    price_per_unit,
    quantity
  ) %>%
  drop_na()


# 4. Scale Numerical Variables

scaled_data <- scale(clustering_data)


# 5. Determine Optimal Number of Clusters

set.seed(123)

silhouette_scores <- numeric()

for (k in 2:8) {
  
  model <- kmeans(
    scaled_data,
    centers = k,
    nstart = 25
  )
  
  silhouette_result <- silhouette(
    model$cluster,
    dist(scaled_data)
  )
  
  silhouette_scores[k] <- mean(
    silhouette_result[, 3]
  )
}


# 6. Display Silhouette Scores

print(silhouette_scores[2:8])


# 7. Select Best Number of Clusters

optimal_k <- which.max(
  silhouette_scores[2:8]
) + 1

cat(
  "\nOptimal Number of Clusters:",
  optimal_k
)


# 8. Build Final K-Means Model

set.seed(123)

clustering_model <- kmeans(
  scaled_data,
  centers = optimal_k,
  nstart = 25
)


# 9. Assign Cluster Labels

clustering_results <- clustering_data %>%
  mutate(
    cluster = factor(
      clustering_model$cluster
    )
  )


# 10. Cluster Summary

cluster_summary <- clustering_results %>%
  group_by(cluster) %>%
  summarise(
    Transaction_Count = n(),
    Average_Price = mean(price_per_unit),
    Average_Quantity = mean(quantity),
    .groups = "drop"
  )

print(cluster_summary)


# 11. Visualise Clusters

ggplot(
  clustering_results,
  aes(
    x = price_per_unit,
    y = quantity,
    colour = cluster
  )
) +
  geom_point(alpha = 0.6) +
  labs(
    title = "Retail Transaction Clusters",
    x = "Price Per Unit",
    y = "Quantity",
    colour = "Cluster"
  ) +
  theme_minimal()


# 12. Save Results

write.csv(
  clustering_results,
  "report/clustering_results.csv",
  row.names = FALSE
)

write.csv(
  cluster_summary,
  "report/clustering_summary.csv",
  row.names = FALSE
)
summary(numeric_data)
