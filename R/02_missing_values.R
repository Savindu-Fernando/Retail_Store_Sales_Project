# Member 2: Savindu
#Task: Missing value investigation
#Script: 02_missing_values.R

# Load required packages
library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

# Load the original dataset
raw_data <- read.csv(
  "data/retail_raw.csv"
)

# Creating a temporary working copy
working_data <- raw_data

# Standardising column names which are in the working copy
working_data <- janitor::clean_names(working_data)

## Initial data set checking -----------------

# displaying data set dimensions
dim(raw_data)

# displaying original column names
names(raw_data)

# displaying cleaned column names
names(working_data)

# inspect data set structure
glimpse(working_data)


#----------------------------------------
# Identify missing values

# For count missing values in each column
missing_counts <- colSums(
  is.na(raw_data)
)

# display missing value counts
print(missing_counts)


#----------------------------------------------------
# Calculating the missing values percentages

# Calculate missing value percentages for each column
missing_percentage <- round(
  colMeans(is.na(raw_data)) * 100,
  2
)

# Display missing value percentages
print(missing_percentage)

#-----------------------------------------------------
#Create missing value report

#Combine missing value counts and percentages
missing_report <- data.frame(
  Column = names(raw_data),
  Missing_Count = as.numeric(missing_counts),
  Missing_Percentage = as.numeric(missing_percentage)
)

#display the missing value report
print(missing_report)

#export the report as a CSV file
write.csv(
  missing_report,
  "report/missing_value_report.csv",
  row.names = FALSE
)

#------------------------------------------------------
#Identify incomplete records

# Identify records containing at least one missing value

incomplete_records <- raw_data[
  !complete.cases(raw_data),
]

# count incomplete records
nrow(incomplete_records)

# display the first incomplete records
head(incomplete_records)

#---------------------------------------------------
# Visualise missing values

# Visualise missing and available values
vis_miss(raw_data)

#-------------------------------------------------
# Investigate missing values by column

# Investigate missing price per unit
missing_prices <- raw_data %>%
  filter(is.na(Price.Per.Unit))

head(missing_prices)

#Investigate missing quantities
missing_quantities <- raw_data %>%
  filter(is.na(Quantity))

head(missing_quantities)

#Investigate missing total spent
missing_total_spent <- raw_data %>%
  filter(is.na(Total.Spent))

head(missing_total_spent)

#Count missing values in each affected column
nrow(missing_prices)
nrow(missing_quantities)
nrow(missing_total_spent)


#-------------------------------------------------------
#Investigate potential value recovery

#Examine combinations of missing values
missing_patterns <- with(
  raw_data,
  table(
    Price_Missing = is.na(Price.Per.Unit),
    Quantity_Missing = is.na(Quantity),
    Total_Spent_Missing = is.na(Total.Spent)
  )
)

print(missing_patterns)

#-------------------------------------------------------
#Verify the relationship between price,

# quantity and total spent
complete_pricing_records <- raw_data %>%
  filter(
    !is.na(Price.Per.Unit),
    !is.na(Quantity),
    !is.na(Total.Spent)
  )

#Calculate expected total spent
complete_pricing_records <- complete_pricing_records %>%
  mutate(
    Calculated_Total = Price.Per.Unit * Quantity,
    Difference = Total.Spent - Calculated_Total
  )

# Summarising the differences
summary(complete_pricing_records$Difference)

#count records where the calculation matches
sum(
  abs(complete_pricing_records$Difference) < 0.01
)

#-----------------------------------------------------------
#Investigate potentially recoverable prices
potential_price_recovery <- missing_prices %>%
  mutate(
    Implied_Price = Total.Spent / Quantity
  )

#display the first potential recovery records
head(
  potential_price_recovery %>%
    select(
      Transaction.ID,
      Price.Per.Unit,
      Quantity,
      Total.Spent,
      Discount.Applied,
      Implied_Price
    )
)

#summarise the calculated prices
summary(potential_price_recovery$Implied_Price)

#Checking for unavailable calculated prices
sum(is.na(potential_price_recovery$Implied_Price))

#---------------------------------------------------------
#Investigate discount information

#display the frequency of each discount value
table(raw_data$Discount.Applied, useNA = "ifany")

# Count blank discount entries
sum(
  trimws(raw_data$Discount.Applied) == "",
  na.rm = TRUE
)

#counting actual NA values
sum(is.na(raw_data$Discount.Applied))

#Display unique discount values
unique(raw_data$Discount.Applied)

#------------------------------------------------------------

#Investigate discount status in records with missing prices
missing_prices_discount <- missing_prices %>%
  mutate(
    Discount_Status = ifelse(
      is.na(Discount.Applied),
      "NA",
      ifelse(
        trimws(Discount.Applied) == "",
        "Blank",
        Discount.Applied
      )
    )
  )

#Count discount statuses among missing-price records
table(missing_prices_discount$Discount_Status)

#Compare discount status with missing-price records across the complete dataset
discount_missing_price_table <- with(
  raw_data,
  table(
    Price_Missing = is.na(Price.Per.Unit),
    Discount_Status = ifelse(
      trimws(Discount.Applied) == "",
      "Blank",
      Discount.Applied
    )
  )
)

print(discount_missing_price_table)

#-------------------------------------------------------
#Summarise potential price recovery by discount status
price_recovery_summary <- potential_price_recovery %>%
  group_by(Discount.Applied) %>%
  summarise(
    Number_of_Records = n(),
    Average_Implied_Price = mean(Implied_Price),
    Minimum_Implied_Price = min(Implied_Price),
    Maximum_Implied_Price = max(Implied_Price),
    .groups = "drop"
  )

print(price_recovery_summary)

#------------------------------------------------------
#Compare price relationships by discount status
price_relationship <- raw_data %>%
  filter(
    !is.na(Price.Per.Unit),
    !is.na(Quantity),
    !is.na(Total.Spent)
  ) %>%
  mutate(
    Calculated_Total = Price.Per.Unit * Quantity,
    Difference = Total.Spent - Calculated_Total
  ) %>%
  group_by(Discount.Applied) %>%
  summarise(
    Number_of_Records = n(),
    Average_Difference = mean(Difference),
    Minimum_Difference = min(Difference),
    Maximum_Difference = max(Difference),
    Matching_Records = sum(abs(Difference) < 0.01),
    .groups = "drop"
  )

print(price_relationship)

#--------------------------------------------------------------
#Validate potential recovered prices

# Find the original observed price range
observed_price_range <- range(
  raw_data$Price.Per.Unit,
  na.rm = TRUE
)

print(observed_price_range)

# checking whether implied prices fall within that range
price_recovery_validation <- potential_price_recovery %>%
  summarise(
    Total_Potential_Recoveries = n(),
    Minimum_Implied_Price = min(Implied_Price),
    Maximum_Implied_Price = max(Implied_Price),
    Prices_Within_Observed_Range = sum(
      Implied_Price >= observed_price_range[1] &
        Implied_Price <= observed_price_range[2]
    ),
    Prices_Outside_Observed_Range = sum(
      Implied_Price < observed_price_range[1] |
        Implied_Price > observed_price_range[2]
    )
  )

print(price_recovery_validation)

#------------------------------------------------------------
#Investigate price increments

# Examine unique observed prices
observed_prices <- sort(
  unique(na.omit(raw_data$Price.Per.Unit))
)

print(observed_prices)

# Examine unique implied prices
implied_prices <- sort(
  unique(potential_price_recovery$Implied_Price)
)

print(implied_prices)

# Counting unique values in both groups
cat("Unique observed prices:", length(observed_prices), "\n")

cat("Unique implied prices:", length(implied_prices), "\n")

# Check how many implied prices already exist in the observed price values
matching_prices <- sum(
  implied_prices %in% observed_prices
)

cat("Implied prices matching observed values:", matching_prices, "\n")

#---------------------------------------------------------------------------
#Validate every potential recovered price

# Check each of the 609 records individually
price_match_check <- potential_price_recovery %>%
  mutate(
    Matches_Observed_Price = Implied_Price %in% observed_prices
  )

# Counting matching and non-matching records
table(price_match_check$Matches_Observed_Price)

#calculate the total number of matching records
cat(
  "Matching records:",
  sum(price_match_check$Matches_Observed_Price),
  "\n"
)

cat(
  "Non-matching records:",
  sum(!price_match_check$Matches_Observed_Price),
  "\n"
)

# display any records with non-matching prices
non_matching_prices <- price_match_check %>%
  filter(!Matches_Observed_Price)

print(non_matching_prices)

#-----------------------------------------------------------------------
# Investigate blank values in character columns
blank_value_report <- raw_data %>%
  summarise(
    across(
      where(is.character),
      ~ sum(trimws(.) == "", na.rm = TRUE)
    )
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Column",
    values_to = "Blank_Count"
  ) %>%
  arrange(desc(Blank_Count))

print(blank_value_report)

#-------------------------------------------------------------------------
# Investigate blank Item values

# Identify records with blank Item values
missing_item_records <- raw_data %>%
  filter(
    is.na(Item) | trimws(Item) == ""
  )

# Count blank Item records by Category
missing_item_by_category <- missing_item_records %>%
  count(Category, sort = TRUE)

# Display the results
print(missing_item_by_category)

#display sample records with missing Item values
head(missing_item_records)

#-------------------------------------------------------------------------
#Investigate available Item names within each Category
item_category_summary <- raw_data %>%
  filter(
    !is.na(Item),
    trimws(Item) != ""
  ) %>%
  group_by(Category) %>%
  summarise(
    Unique_Items = n_distinct(Item),
    Available_Records = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(Unique_Items))

# display the results
print(item_category_summary)

#Display available item names for each category
item_category_mapping <- raw_data %>%
  filter(
    !is.na(Item),
    trimws(Item) != ""
  ) %>%
  distinct(Category, Item) %>%
  arrange(Category, Item)

print(as_tibble(item_category_mapping), n = Inf)

#-------------------------------------------------------------------------
#Investigate blank Discount.Applied values

# Identify records with blank discount values
missing_discount_records <- raw_data %>%
  filter(
    is.na(Discount.Applied) |
      trimws(Discount.Applied) == ""
  )

# Investigate blank discount values by category
discount_by_category <- missing_discount_records %>%
  count(Category, sort = TRUE)

print(discount_by_category)

# Investigate blank discount values by payment method
discount_by_payment <- missing_discount_records %>%
  count(Payment.Method, sort = TRUE)

print(discount_by_payment)

# Investigate blank discount values by location
discount_by_location <- missing_discount_records %>%
  count(Location, sort = TRUE)

print(discount_by_location)


#-----------------------------------------------------------------
#Investigate discount status against transaction values

# Create a temporary discount status variable
discount_analysis <- raw_data %>%
  mutate(
    Discount_Status = case_when(
      is.na(Discount.Applied) |
        trimws(Discount.Applied) == "" ~ "Missing",
      trimws(Discount.Applied) == "True" ~ "True",
      trimws(Discount.Applied) == "False" ~ "False",
      TRUE ~ "Other"
    )
  )

# Compare transaction quantity by discount status
discount_quantity_summary <- discount_analysis %>%
  group_by(Discount_Status) %>%
  summarise(
    Number_of_Records = n(),
    Average_Quantity = mean(Quantity, na.rm = TRUE),
    Minimum_Quantity = min(Quantity, na.rm = TRUE),
    Maximum_Quantity = max(Quantity, na.rm = TRUE),
    .groups = "drop"
  )

print(discount_quantity_summary)

# Compare total spending by discount status
discount_spending_summary <- discount_analysis %>%
  group_by(Discount_Status) %>%
  summarise(
    Number_of_Records = n(),
    Average_Total_Spent = mean(Total.Spent, na.rm = TRUE),
    Minimum_Total_Spent = min(Total.Spent, na.rm = TRUE),
    Maximum_Total_Spent = max(Total.Spent, na.rm = TRUE),
    .groups = "drop"
  )

print(discount_spending_summary)


# ------------------------------------------------
# FINAL: UPDATE MISSING VALUE REPORT
# Count both NA values and blank character values
# ------------------------------------------------

missing_value_report <- data.frame(
  Column = names(raw_data),
  
  Missing_Count = sapply(raw_data, function(x) {
    
    na_count <- sum(is.na(x))
    
    blank_count <- if (is.character(x) || is.factor(x)) {
      sum(!is.na(x) & trimws(as.character(x)) == "")
    } else {
      0
    }
    
    na_count + blank_count
  })
)

# Calculate missing percentages
missing_value_report$Missing_Percentage <-
  round(
    missing_value_report$Missing_Count / nrow(raw_data) * 100,
    2
  )

# Display the updated report
print(missing_value_report, row.names = FALSE)

# Save the updated report
write.csv(
  missing_value_report,
  "report/missing_value_report.csv",
  row.names = FALSE
)



##################################################
# FINAL: MISSING VALUE TREATMENT RECOMMENDATIONS #
# Investigation findings and proposed treatments #
##################################################

# 1. Price Per Unit
# 609 missing records were identified.
# All 609 records have available Quantity and Total Spent.
# Total Spent / Quantity reproduces the observed Price Per Unit
# values in the complete records investigated.
# Recommendation: Propose logical recovery using this formula,
# subject to group approval.

# 2. Quantity
# 604 missing records were identified.
# These records also have missing Total Spent values.
# Recommendation: Do not estimate Quantity without reliable
# supporting transaction information.

# 3. Total Spent
# 604 missing records were identified.
# These records also have missing Quantity values.
# Recommendation: Do not calculate Total Spent without
# reliable Quantity information and an approved business rule.

# 4. Item
# 1,213 blank records were identified.
# 25 unique item names were found within each category.
# Therefore, Category alone cannot identify the missing Item.
# Recommendation: Do not assign an item based only on Category.
# Investigate whether another reliable source can recover it.

# 5. Discount Applied
# 4,199 blank records were identified.
# Average Quantity and Total Spent were similar across
# missing, True and False discount groups.
# These variables do not establish the missing discount status.
# Recommendation: Preserve as missing unless reliable
# supporting evidence becomes available.


                          ## MISSING VALUE INVESTIGATION by Member 2- Savindu


#-----------------------------------------------------------------------------
# Create missing value treatment recommendations
missing_value_treatment_recommendations <- data.frame(
  Column = c(
    "Price Per Unit",
    "Quantity",
    "Total Spent",
    "Item",
    "Discount Applied"
  ),
  
  Missing_Count = c(
    609, 604, 604, 1213, 4199
  ),
  
  Recommended_Treatment = c(
    "Investigate logical recovery using Total Spent / Quantity. Subject to group approval.",
    "Do not estimate without reliable supporting transaction information.",
    "Do not calculate without reliable Quantity information and an approved business rule.",
    "Do not assign an Item based only on Category. Investigate another reliable source.",
    "Preserve as missing unless reliable supporting evidence becomes available."
  ),
  
  stringsAsFactors = FALSE
)

# Save recommendations as CSV
write.csv(
  missing_value_treatment_recommendations,
  "report/missing_value_treatment_recommendations.csv",
  row.names = FALSE
)

# Display recommendations
print(missing_value_treatment_recommendations)












