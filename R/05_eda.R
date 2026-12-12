#PERFORMING EXPLORATORY DATA ANALYSIS ON THE FINAL CLEANED RETAIL DATASET
library(tidyverse)
library(janitor)
library(skimr)


cleaned_data <- read.csv("data/retail_clean.csv")

cleaned_data <- janitor::clean_names(cleaned_data)


#Initial Dataset Overview
cat("DATASET DIMENSIONS")
print(dim(cleaned_data))

cat("COLUMN NAMES")
print(names(cleaned_data))

cat("DATA STRUCTURE")
str(cleaned_data)

cat("SUMMARY STATISTICS")
summary(cleaned_data)

cat("DETAILED DATASET OVERVIEW")
skim(cleaned_data)


#Prepare Date Variables
cleaned_data <- cleaned_data %>% mutate(transaction_date = as.Date(transaction_date),month = format(transaction_date, "%B"),day_of_week = weekdays(transaction_date))


#Numerical Variable Distributions
numerical_data <- cleaned_data %>% select(
    price_per_unit,
    quantity,
    total_spent
  )

numerical_data %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Value"
  ) %>%
  ggplot(
    aes(x = Value)
  ) +
  geom_histogram(
    bins = 30,
    fill = "steelblue",
    colour = "white"
  ) +
  facet_wrap(
    ~ Variable,
    scales = "free"
  ) +
  labs(
    title = "Distribution of Numerical Variables",
    x = "Value",
    y = "Frequency"
  ) +
  theme_minimal()


#Total Spending Distribution
ggplot(
  cleaned_data,
  aes(x = total_spent)
) +
  geom_histogram(
    bins = 30,
    fill = "darkgreen",
    colour = "white"
  ) +
  labs(
    title = "Distribution of Total Spending",
    x = "Total Spent",
    y = "Frequency"
  ) +
  theme_minimal()


#Sales by Product Category
category_sales <- cleaned_data %>%
  group_by(category) %>%
  summarise(
    Total_Sales = sum(total_spent, na.rm = TRUE),
    Transaction_Count = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(Total_Sales))

print(category_sales)

ggplot(
  category_sales,
  aes(
    x = reorder(category, Total_Sales),
    y = Total_Sales
  )
) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(
    title = "Total Sales by Product Category",
    x = "Category",
    y = "Total Sales"
  ) +
  theme_minimal()


#Average Spending by Payment Method
payment_analysis <- cleaned_data %>%
  group_by(payment_method) %>%
  summarise(
    Average_Spending = mean(
      total_spent,
      na.rm = TRUE
    ),
    Transaction_Count = n(),
    .groups = "drop"
  )

print(payment_analysis)

ggplot(
  payment_analysis,
  aes(
    x = payment_method,
    y = Average_Spending
  )
) +
  geom_col(fill = "darkorange") +
  labs(
    title = "Average Spending by Payment Method",
    x = "Payment Method",
    y = "Average Spending"
  ) +
  theme_minimal()


#Transaction Quantity Analysis
ggplot(
  cleaned_data,
  aes(x = quantity)
) +
  geom_bar(fill = "purple") +
  labs(
    title = "Transaction Quantity Distribution",
    x = "Quantity",
    y = "Frequency"
  ) +
  theme_minimal()


#Price vs Quantity Relationship
ggplot(
  cleaned_data,
  aes(
    x = price_per_unit,
    y = quantity
  )
) +
  geom_point(alpha = 0.5) +
  labs(
    title = "Relationship Between Price and Quantity",
    x = "Price Per Unit",
    y = "Quantity"
  ) +
  theme_minimal()


#Discount Analysis
discount_analysis <- cleaned_data %>%
  group_by(discount_applied) %>%
  summarise(
    Transaction_Count = n(),
    Average_Spending = mean(
      total_spent,
      na.rm = TRUE
    ),
    .groups = "drop"
  )

print(discount_analysis)

ggplot(
  discount_analysis,
  aes(
    x = discount_applied,
    y = Transaction_Count
  )
) +
  geom_col(fill = "coral") +
  labs(
    title = "Transactions by Discount Status",
    x = "Discount Applied",
    y = "Number of Transactions"
  ) +
  theme_minimal()


#Monthly Transaction Analysis
monthly_analysis <- cleaned_data %>%
  filter(!is.na(transaction_date)) %>%
  group_by(
    month = format(transaction_date, "%Y-%m")
  ) %>%
  summarise(
    Total_Sales = sum(
      total_spent,
      na.rm = TRUE
    ),
    Transaction_Count = n(),
    .groups = "drop"
  )

print(monthly_analysis)

ggplot(
  monthly_analysis,
  aes(
    x = month,
    y = Total_Sales,
    group = 1
  )
) +
  geom_line() + geom_point() +
  labs(
    title = "Monthly Total Sales",
    x = "Month",
    y = "Total Sales"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )


#Correlation Analysis
correlation_data <- cleaned_data %>%
  select(
    price_per_unit,
    quantity,
    total_spent
  )

correlation_matrix <- cor(
  correlation_data,
  use = "complete.obs"
)

print(correlation_matrix)


#FINAL STEP:Save the EDA Summary Tables
write.csv(category_sales,"report/category_sales.csv",row.names = FALSE)

write.csv(payment_analysis,"report/payment_analysis.csv",row.names = FALSE)

write.csv(discount_analysis,"report/discount_analysis.csv",row.names = FALSE)

write.csv(monthly_analysis,"report/monthly_analysis.csv",row.names = FALSE)

write.csv(correlation_matrix,"report/correlation_matrix.csv")
