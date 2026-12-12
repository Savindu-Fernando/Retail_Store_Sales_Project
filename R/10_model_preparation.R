#install.packages("tidyverse")
#install.packages("janitor")
#install.packages("skimr")
#install.packages("naniar")

library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

raw_data <- read.csv(
  "data/retail_raw.csv"
)

# Convert column names into a consistent format

raw_data <- janitor::clean_names(raw_data)

# VARIABLE IDENTIFY
# Numerical Columns identify

numeric_columns <- names(
  raw_data[
    sapply(raw_data, is.numeric)
    
  ]
)

# Categorical columns identtify

categorical_columns <- names(
  raw_data[
    sapply(raw_data, function(x){
      is.character(x) || is.factor(x)
    })
  ]
)

# Display results

cat("Numerical Columns:\n")
print(numeric_columns)

cat("\nCategorical columns:\n")
print(categorical_columns)

# COUNT UNIQUE VALUES

unique_counts <- sapply(
  raw_data,
  function(x) {
    length(unique(x))
  }
)

print(unique_counts)

# INSPECT CATEGORICAL VALUES

# Available product categories
unique(raw_data$category)

# Available payment methods
unique(raw_data$payment_method)

# Available location
unique(raw_data$location)


# NUMERICAL VALUE RANGES

# Summary of numerical columns

summary(
  raw_data[
    numeric_columns
  ]
)


# VARIABLE PREPARATION REPORT

preparation_report <- data.frame(
  
  variable = c(
    "category",
    "payment_method",
    "location",
    "price_per_unit",
    "quantity",
    "total_spent",
    "customer_id",
    "transaction_id"
    
  ),
  
  preparation = c(
    "Investigate One-Hot Encoding",
    "Investigate One-Hot Encoding",
    "Investigate One-Hot Encoding",
    "Investigate Scaling",
    "Investigate Scaling",
    "Investigate Scaling",
    "Identifier - Exclude from ordinary predictors",
    "Identifier - Exclude from ordinary predictors"
    
  )
)
print(preparation_report)

write.csv(
  preparation_report,
  "report/preprocessing_proposal.csv",
  row.names = FALSE
  
)