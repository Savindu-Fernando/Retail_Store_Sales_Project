#Phase 4: Integrating the data cleaning functions

library(tidyverse)
library(janitor)

raw_data <- read.csv("data/retail_raw.csv", check.names = FALSE)

raw_data <- janitor::clean_names(raw_data)

working_data <- raw_data


#APPLYING THE CREATED FUNCTIONS
#--------------------------------
#Standardisation Function (Yugeeth)
standardise_data <- function(data) {
  
  #Replace blank text values with NA
  character_columns <- names(data)[sapply(data, is.character)]
  
  for (column in character_columns) {
    
    blank_values <- !is.na(data[[column]]) & trimws(data[[column]]) == ""
    
    data[[column]] [blank_values] <- NA_character_
  }
  
  #Convert categorical columns into factors
  data$category <- as.factor(data$category)
  data$item <- as.factor(data$item)
  data$payment_method <- as.factor(data$payment_method)
  data$location <- as.factor(data$location)
  
  
  #Convert transaction_date into Date Format
  data$transation_date <- as.Date(data$transaction_date, format = "%y-%m-%d")
  
  #Convert discount_applied into logical values
  data$discount_applied <- dplyr::case_when(
    tolower(data$discount_applied) == "true" ~ TRUE,
    tolower(data$discount_applied) == "false" ~ FALSE,
    TRUE ~ NA
  ) 
  
  return(data)
}


#--------------------------------
#Missing Value Treatment Function (Savindu)
handle_missing_values <- function(data) {
  
  #Identify prices that can be recovered
  recoverable_price <- is.na(data$price_per_unit) & !is.na(data$total_spent) & !is.na(data$quantity) & data$quantity != 0
  
  #Recover missing prices
  data$price_per_unit[recoverable_price] <- data$total_spent[recoverable_price] / data$quantity[recoverable_price]
  
  cat("Prices recovered:", sum(recoverable_price),"\n")
  
  return(data)
}



#--------------------------------
#CLEANING FUNCTIONS

cleaned_data <- standardise_data(working_data)

cleaned_data <- handle_missing_values(cleaned_data)


#--------------------------------
#DATA QUALITY VALIDATION
cat("\nFINAL DATA VALIDATION\n")

#dataset dimensions
cat("Original Dataset Dimensions:\n")
print(dim(raw_data))

cat("Cleaned Dataset Dimensions:\n")
print(dim(cleaned_data))


#missing values
cat("Missing Values by Column:\n")
print(colSums(is.na(cleaned_data)))

#remaining blank text values
remaining_blanks <- sapply(cleaned_data, function(x){
  if(is.character(x)) {
    sum(trimws(x) == "", na.rm = TRUE)
  } else {
    0
  }
})

cat("Remaining Blank Text Values:\n")
print(remaining_blanks)

#duplicate records
cat("Duplicate Records:", sum(duplicated(cleaned_data)),"\n")

# Data types
cat("Final data types:\n")
str(cleaned_data)

# Check numerical relationship
valid_rows <- complete.cases(
  cleaned_data[, c(
    "price_per_unit",
    "quantity",
    "total_spent"
  )]
)

calculated_total <-
  cleaned_data$price_per_unit[valid_rows] * cleaned_data$quantity[valid_rows]
  
actual_total <- cleaned_data$total_spent[valid_rows]

mismatches <- sum(abs(actual_total - calculated_total) > 0.000001)

cat(
  "\nNumerical relationship mismatches:", mismatches, "\n")


##--------------------------------
#EXPORT THE FINAL CLEANED DATASET

write.csv(
  cleaned_data,
  "data/retail_clean.csv",
  row.names = FALSE,
  na = ""
)

cat("Final cleaned dataset exported successfully!\n")



