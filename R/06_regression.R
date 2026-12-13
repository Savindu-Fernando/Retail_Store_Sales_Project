# 06_regression.R

# 1. Load Libraries

library(tidyverse)
library(caret)


# 2. Load Cleaned Dataset

cleaned_data <- read.csv(
  "data/retail_clean.csv",
  stringsAsFactors = FALSE
)

cleaned_data <- janitor::clean_names(cleaned_data)


# 3. Prepare Dataset

regression_data <- cleaned_data %>%
  mutate(
    transaction_date = as.Date(transaction_date),
    month = as.factor(format(transaction_date, "%m")),
    day_of_week = as.factor(
      weekdays(transaction_date)
    )
  ) %>%
  select(
    total_spent,
    category,
    payment_method,
    location,
    discount_applied,
    month,
    day_of_week
  ) %>%
  drop_na()

regression_data <- regression_data %>%
  mutate(
    across(
      where(is.character),
      as.factor
    )
  )


# 4. Split Dataset into Training and Testing Sets

set.seed(123)

train_index <- createDataPartition(
  regression_data$total_spent,
  p = 0.80,
  list = FALSE
)

train_data <- regression_data[train_index, ]

test_data <- regression_data[-train_index, ]


# 5. Build Linear Regression Model

regression_model <- lm(
  total_spent ~ .,
  data = train_data
)


# 6. Generate Predictions

predictions <- predict(
  regression_model,
  newdata = test_data
)


# 7. Model Evaluation

actual_values <- test_data$total_spent

mae <- mean(
  abs(actual_values - predictions)
)

rmse <- sqrt(
  mean((actual_values - predictions)^2)
)

r_squared <- 1 -
  sum((actual_values - predictions)^2) /
  sum((actual_values - mean(actual_values))^2)


# 8. Display Results

cat("\nREGRESSION MODEL RESULTS\n")

cat("\nMean Absolute Error:", mae)

cat("\nRoot Mean Squared Error:", rmse)

cat("\nR-Squared:", r_squared)


# 9. Actual vs Predicted Values

regression_results <- data.frame(
  Actual = actual_values,
  Predicted = predictions
)

print(head(regression_results, 10))


# 10. Visualise Actual vs Predicted Values

ggplot(
  regression_results,
  aes(x = Actual, y = Predicted)
) +
  geom_point(alpha = 0.5) +
  geom_abline(
    intercept = 0,
    slope = 1,
    linetype = "dashed"
  ) +
  labs(
    title = "Actual vs Predicted Total Spending",
    x = "Actual Total Spending",
    y = "Predicted Total Spending"
  ) +
  theme_minimal()


# 11. Save Results

write.csv(
  regression_results,
  "report/regression_results.csv",
  row.names = FALSE
)

write.csv(
  data.frame(
    MAE = mae,
    RMSE = rmse,
    R_Squared = r_squared
  ),
  "report/regression_metrics.csv",
  row.names = FALSE
)
