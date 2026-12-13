#DATA AUDIT 
install.packages("janitor")
install.packages("skimr")
install.packages("naniar")

library(tidyverse)
library(janitor)
library(skimr)
library(naniar)


#Loading the original dataset
raw_data <- read.csv("data/retail_raw.csv")

view(raw_data)

#Created a temporary "experimental" copy
working_data <- raw_data

raw_data <- janitor::clean_names(raw_data)


#-----------------------
#Structure & Composition of the dataset
cat("Dataset Dimensions:\n")
print(dim(raw_data))

cat("\nTotal Records:\n")
print(nrow(raw_data))

cat("\nTotal Columns:\n")
print(ncol(raw_data))

cat("\nColumn Names:\n")
print(names(raw_data))

cat("\nDataset Structure:\n")
str(raw_data)


#-----------------------
#Missing Information Overview

#1.Missing values per column
colSums(is.na(raw_data))

#2.Total missing values
sum(is.na(raw_data))

#3.Duplicate records (NO duplicate records)
sum(duplicated(raw_data))

#4.Unique values per column
sapply(raw_data, function(x) {length(unique(x))})


#-----------------------
#NUMERICAL VARIABLE OVERVIEW
numeric_data <- raw_data %>% select(where(is.numeric))

summary(numeric_data)


#-----------------------
#CATEGORICAL VARIABLE OVERVIEW

#Display textual information
categorical_data <- raw_data %>% select(where(is.character))

lapply(categorical_data, unique)


#-----------------------
#NUMERICAL RELATIONSHIP CHECK

#Investigate whether (Total Spent = Price Per Unit * Quantity)
calculated_total <- raw_data$price_per_unit * raw_data$quantity

comparison <- data.frame(Original_Total = raw_data$total_spent, Calculated_Total = calculated_total)

head(comparison)

#Investigate the difference
comparison$difference <- comparison$Original_Total - comparison$Calculated_Total

summary(comparison$difference)



#-----------------------
#THE DATA AUDIT SUMMARY

data_audit <- data.frame( 
  Metric = c("Total Records", "Total Columns", "Total Missing Values", "Duplicate Records", "Missing Values by Column"),
  
  Result = c(nrow(raw_data), ncol(raw_data), sum(is.na(raw_data)), sum(duplicated(raw_data)), paste(names(raw_data), colSums(is.na(raw_data)), sep = ": ", collapse = "; ")
             )
  )

#Actually creating the report
write.csv(data_audit, "report/data_audit.csv", row.names = FALSE)

cat("Data Audit Summary Exported Successfully.\n")


#------------------------
#Phase 3

#Count the NA values
na_count <- sapply(raw_data, function(x) {
  sum(is.na(x)) })


#Count blank text values
blank_count <- sapply(raw_data, function(x) {
  if(is.character(x)) {
    sum(trimws(x) == "", na.rm = TRUE)
  } else {
    0
  }
})

#Create audit table
data_audit <- data.frame(
  Variable = names(raw_data),
  NA_Count = as.numeric(na_count),
  Blank_Count = as.numeric(blank_count),
  Total_Missing = as.numeric(na_count + blank_count)
)

#Displaying the Missing Value Summary
print(data_audit)
View(data_audit)

#Displaying overall dataset information 
cat("Total Records:", nrow(raw_data))
cat("Total Columns:", ncol(raw_data))
cat("Duplicate Records:", sum(duplicated(raw_data)))
cat("Total Missing Values:", sum(data_audit$Total_Missing))


