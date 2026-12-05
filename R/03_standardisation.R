library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

#original dataset
raw_data <- read.csv(
  "data/retail_raw.csv"
)

#temporary working copy
working_data <- raw_data

#converting column names into a consistent format
working_data <- janitor::clean_names(raw_data)

#cleaned column names
names(raw_data)

#identifying categorical variables
categorical_columns <- names(
  raw_data[
    sapply(raw_data, function(x) {
      is.character(x) || is.factor(x)
    })
  ]
)

print(categorical_columns)


#inspecting unique categorical values
for (column in categorical_columns) {
  
  cat("\nColumn:", column, "\n")
  
  print(unique(raw_data[[column]]))
  
}

#whitespace
for (column in categorical_columns) {
  
  values <- raw_data[[column]]
  
  whitespace_count <- sum(
    values != trimws(values),
    na.rm = TRUE
  )
  
  cat(
    column,
    ":",
    whitespace_count,
    "values with extra whitespace\n"
  )
  
}

#capitalization
unique(tolower(raw_data$payment_method))
unique(tolower(raw_data$location))
unique(tolower(raw_data$category))

#data type
str(raw_data)

data_type_report <- data.frame(
  
  Column = names(raw_data),
  
  Data_Type = sapply(raw_data, function(x) {
    class(x)[1]
  })
  
)

print(data_type_report)

#dates
class(raw_data$transaction_date)
head(raw_data$transaction_date)
unique(substr(raw_data$transaction_date, 1, 4))

#date parsing without changing data
test_dates <- as.Date(
  raw_data$transaction_date,
  format = "%Y-%m-%d"
)

sum(is.na(test_dates))

sum(is.na(raw_data$transaction_date))

sum(!is.na(raw_data$transaction_date) & is.na(test_dates))

#numerical type
class(raw_data$price_per_unit)
class(raw_data$quantity)
class(raw_data$total_spent)








