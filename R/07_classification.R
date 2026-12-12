# 07_classification.R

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

classification_data <- cleaned_data %>%
  mutate(
    transaction_date = as.Date(transaction_date),
    month = as.factor(format(transaction_date, "%m")),
    day_of_week = as.factor(
      weekdays(transaction_date)
    ),
    discount_applied = tolower(
      trimws(as.character(discount_applied))
    )
  ) %>%
  filter(
    discount_applied %in% c("true", "false")
  ) %>%
  mutate(
    discount_applied = factor(
      discount_applied,
      levels = c("false", "true")
    )
  ) %>%
  select(
    discount_applied,
    category,
    payment_method,
    location,
    price_per_unit,
    quantity,
    month,
    day_of_week
  ) %>%
  drop_na()

classification_data <- classification_data %>%
  mutate(
    across(
      where(is.character),
      as.factor
    )
  )


# 4. Split Dataset into Training and Testing Sets

set.seed(123)

train_index <- createDataPartition(
  classification_data$discount_applied,
  p = 0.80,
  list = FALSE
)

train_data <- classification_data[train_index, ]

test_data <- classification_data[-train_index, ]


# 5. Build Logistic Regression Model

classification_model <- glm(
  discount_applied ~ .,
  data = train_data,
  family = binomial
)


# 6. Generate Predictions

predicted_probabilities <- predict(
  classification_model,
  newdata = test_data,
  type = "response"
)

predicted_classes <- ifelse(
  predicted_probabilities >= 0.5,
  "true",
  "false"
)

predicted_classes <- factor(
  predicted_classes,
  levels = c("false", "true")
)


# 7. Confusion Matrix

confusion_results <- confusionMatrix(
  predicted_classes,
  test_data$discount_applied,
  positive = "true"
)

print(confusion_results)


# 8. Extract Evaluation Metrics

accuracy <- confusion_results$overall["Accuracy"]

precision <- confusion_results$byClass["Precision"]

recall <- confusion_results$byClass["Recall"]

f1_score <- confusion_results$byClass["F1"]


# 9. Display Results

cat("\nCLASSIFICATION MODEL RESULTS\n")

cat("\nAccuracy:", accuracy)

cat("\nPrecision:", precision)

cat("\nRecall:", recall)

cat("\nF1 Score:", f1_score)


# 10. Save Results

write.csv(
  as.data.frame.matrix(
    confusion_results$table
  ),
  "report/classification_confusion_matrix.csv"
)

write.csv(
  data.frame(
    Accuracy = accuracy,
    Precision = precision,
    Recall = recall,
    F1_Score = f1_score
  ),
  "report/classification_metrics.csv",
  row.names = FALSE
)