install.packages("janitor")
install.packages("skimr")
install.packages("naniar")

#Loading the libraries
library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

raw_data <- read.csv("data/retail_raw.csv")

# Convert column names into a consistent format
raw_data <- janitor::clean_names(raw_data)
#=========================================================

#Identify numerical columns
numeric_data <- raw_data %>%
  select(where(is.numeric))

names(numeric_data)
#==========================================================

#Generate numerical summaries
summary(numeric_data)
#==========================================================

#Investigate invalid numerical values

#Negative prices
sum(
  raw_data$price_per_unit < 0,
  na.rm = TRUE
)

#Negative quantities
sum(
  raw_data$quantity < 0,
  na.rm = TRUE
)

#Zero quantities
sum(
  raw_data$quantity == 0,
  na.rm = TRUE
)

#Negative total amounts
sum(
  raw_data$total_spent < 0,
  na.rm = TRUE
)
#========================================================

#IQR outlier detection
Q1 <- quantile(
  raw_data$price_per_unit,
  0.25,
  na.rm = TRUE
)

Q3 <- quantile(
  raw_data$price_per_unit,
  0.75,
  na.rm = TRUE
)

IQR_value <- IQR(
  raw_data$price_per_unit,
  na.rm = TRUE
)

lower_bound <- Q1 - 1.5 * IQR_value
upper_bound <- Q3 + 1.5 * IQR_value

cat("Lower boundary:", lower_bound, "\n")

cat("Upper boundary:", upper_bound, "\n")
#=========================================================

#Identify potential outliers
price_outliers <- raw_data %>%
  filter(
    price_per_unit < lower_bound |
    price_per_unit > upper_bound
  )

head(price_outliers)
#=========================================================

#Visualise outliers
boxplot(
  raw_data$price_per_unit,
  main = "Price Per Unit Outlier Investigation",
  ylab = "Price Per Unit"
)

#For quantity
boxplot(
  raw_data$quantity,
  main = "Quantity Outlier Investigation",
  ylab = "Quantity"
)
#=========================================================

#Distribution Investigation
hist(
  raw_data$total_spent,
  main = "Distribution of Total Spent",
  xlab = "Total Spent"
)
#=========================================================

#Test log transformation 
hist(
  raw_data$total_spent,
  main = "Original Total Spent"
)
#=========================================================

#LOg transformation tested on positive values
log_total <- log1p(
  raw_data$total_spent
)

hist(
  log_total,
  main = "Log Transformed Total Spent"
)


#---------------------------------------------------------
#phase3
#IQR Outlier Investigation

#---------------------------------------------------------
numeric_columns <- c(
  "price_per_unit",
  "quantity",
  "total_spent"
)

outlier_summary <- data.frame()

for (column in numeric_columns) {
  
  values <- raw_data[[column]]
  
  Q1 <- quantile(values, 0.25, na.rm = TRUE)
  Q3 <- quantile(values, 0.75, na.rm = TRUE)
  
  IQR_value <- IQR(values, na.rm = TRUE)
  
  lower_bound <- Q1 - 1.5 * IQR_value
  
  upper_bound <- Q3 + 1.5 * IQR_value
  
  outlier_count <- sum(
    values < lower_bound | values > upper_bound,
    na.rm = TRUE
  )
  
  outlier_summary <- rbind(
    outlier_summary,
    data.frame(
      Variable = column,
      Lower_Bound = lower_bound,
      Upper_Bound = upper_bound,
      Outlier_Count = outlier_count
    )
  )
}

print(outlier_summary)
View(outlier_summary)

