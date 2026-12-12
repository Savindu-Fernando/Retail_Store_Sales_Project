library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

raw_data <- read.csv(
  "data/retail_raw.csv")


# Convert column names into a consistent format
#----------------------------------------------
raw_data <- janitor::clean_names(raw_data)


#Count missing values per column
#-------------------------------
missing_counts <- colSums(
  is.na(raw_data)
)
print(missing_counts)


#Missing value percentages
#-------------------------
missing_percentage <- round(
  colMeans(is.na(raw_data)) * 100,2
)
print(missing_percentage)


#Missing value report
#--------------------
missing_report <- data.frame(
  
  Column = names(raw_data),
  
  Missing_Count = colSums(is.na(raw_data)),
  
  Missing_Percentage = round(
    colMeans(is.na(raw_data)) * 100,2
  )
)

print(missing_report)


# Save this output export it for the project documentation
#---------------------------------------------------------
write.csv(
  missing_report,
  "report/missing_value_report.csv",
  row.names = FALSE
)


# Identify incomplete records
#----------------------------
incomplete_records <- raw_data[
  !complete.cases(raw_data),
]

# Number of incomplete records
nrow(incomplete_records)

# display incomplete records
head(incomplete_records)


#Visualise missing values
#------------------------
library(naniar)
vis_miss(raw_data)


#Inspect records with missing item values
#----------------------------------------

# Inspect records with missing item values
missing_items <- raw_data %>%
  filter(is.na(item))

head(missing_items)

# Inspect missing quantities
#----------------------------
missing_quantities <- raw_data %>%
  filter(is.na(quantity))

head(missing_quantities)

# Inspect records with missing category values
#----------------------------------------------
missing_categories <- raw_data %>%
  filter(is.na(category))

head(missing_categories)


# Inspect records with missing price per unit values
#---------------------------------------------------
missing_prices <- raw_data %>%
  filter(is.na(price_per_unit))

head(missing_prices)


# Inspect records with missing total spent values
#------------------------------------------------
missing_total_spent <- raw_data %>%
  filter(is.na(total_spent))

head(missing_total_spent)


# Inspect records with missing payment method values
#----------------------------------------------------
missing_payment_methods <- raw_data %>%
  filter(is.na(payment_method))

head(missing_payment_methods)


# Inspect records with missing location values
#----------------------------------------------
missing_locations <- raw_data %>%
  filter(is.na(location))

head(missing_locations)


# Inspect records with missing transaction date values
#------------------------------------------------------
missing_transaction_dates <- raw_data %>%
  filter(is.na(transaction_date))

head(missing_transaction_dates)


# Inspect records with missing discount applied values
#-----------------------------------------------------
missing_discount_applied <- raw_data %>%
  filter(is.na(discount_applied))

head(missing_discount_applied)


# Investigate potential recovery
#-------------------------------

# Check records where Price Per Unit, Quantity and Total Spent are available
#----------------------------------------------------------------------------

complete_transactions <- raw_data %>%
  filter(
    !is.na(price_per_unit),
    !is.na(quantity),
    !is.na(total_spent)
  )

head(complete_transactions)


# Compare calculated Total Spent with actual Total Spent
#-------------------------------------------------------

transaction_comparison <- complete_transactions %>%
  mutate(
    calculated_total = price_per_unit * quantity
  ) %>%
  mutate(
    difference = round(total_spent - calculated_total, 2)
  )

head(transaction_comparison)


# Investigate potentially recoverable Total Spent values
#-------------------------------------------------------
potential_total_recovery <- raw_data %>%
  filter(
    is.na(total_spent),
    !is.na(price_per_unit),
    !is.na(quantity)
  ) %>%
  mutate(
    calculated_total = price_per_unit * quantity
  )

head(potential_total_recovery)


# Investigate potentially recoverable Price Per Unit values
#----------------------------------------------------------
potential_price_recovery <- raw_data %>%
  filter(
    is.na(price_per_unit),
    !is.na(total_spent),
    !is.na(quantity),
    quantity != 0
  ) %>%
  mutate(
    calculated_price = total_spent / quantity
  )

head(potential_price_recovery)


# Investigate potentially recoverable Quantity values
#----------------------------------------------------
potential_quantity_recovery <- raw_data %>%
  filter(
    is.na(quantity),
    !is.na(total_spent),
    !is.na(price_per_unit),
    price_per_unit != 0
  ) %>%
  mutate(
    calculated_quantity = total_spent / price_per_unit
  )

head(potential_quantity_recovery)


# Investigate discount information
#---------------------------------
table(raw_data$discount_applied, useNA = "ifany") 



#------------------------------------------------------------------------------
#### Phase 3 ###
#Numerical Missing Value Treatment
#----------------------------------

handle_missing_values <- function(data) {
  recoverable_price <- is.na(data$price_per_unit) &
    !is.na(data$total_spent) &
    !is.na(data$quantity) &
    data$quantity != 0
  
  data$price_per_unit[recoverable_price] <-
    data$total_spent[recoverable_price] /
    data$quantity[recoverable_price]
  
  cat(
    "Prices recovered:",
    sum(recoverable_price),
    "\n"
  )
  
  cat(
    "Missing prices remaining:",
    sum(is.na(data$price_per_unit)),
    "\n"
  )
  
  cat(
    "Missing quantities remaining:",
    sum(is.na(data$quantity)),
    "\n"
  )
  
  cat(
    "Missing total_spent remaining:",
    sum(is.na(data$total_spent)),
    "\n"
  )
  
  return(data)
}

# Test the function on a working copy
working_data <- raw_data

test_data <- handle_missing_values(working_data)

