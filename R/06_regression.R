# 06_regression.R #
# Data Modelling - Regression Investigation (Before data cleaning) #

#Install Packages

#install.packages("tidyverse")
#install.packages("janitor")
#install.packages("skimr")
#install.packages("naniar")

# Load libraries
library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

# Load dataset
raw_data <- read.csv(
  "data/retail_raw.csv",
  stringsAsFactors = FALSE
)

# Clean column names
raw_data <- clean_names(raw_data)

# Working copy
working_data <- raw_data

# Inspect dataset
names(raw_data)
dim(raw_data)
str(raw_data)

# Summary statistics
summary(raw_data)

# Missing values
vis_miss(raw_data)

# Dataset overview
skim(raw_data)

# Potential regression target investigation

summary(raw_data$total_spent)

hist(
  raw_data$total_spent,
  main = "Distribution of Total Spent",
  xlab = "Total Spent"
)

boxplot(
  raw_data$total_spent,
  main = "Outliers in Total Spent"
)

