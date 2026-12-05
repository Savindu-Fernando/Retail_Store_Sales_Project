# 08_clustering.R
# Data Modelling - Clustering Investigation (Before data cleaning) #

#Install Packages

#install.packages("tidyverse")
#install.packages("janitor")
#install.packages("skimr")
#install.packages("naniar")

library(tidyverse)
library(janitor)
library(skimr)
library(naniar)

raw_data <- read.csv(
  "data/retail_raw.csv",
  stringsAsFactors = FALSE
)

raw_data <- clean_names(raw_data)

working_data <- raw_data

names(raw_data)
dim(raw_data)
str(raw_data)

summary(raw_data)

vis_miss(raw_data)

skim(raw_data)

# Investigate numerical variables for clustering

summary(raw_data$price_per_unit)
summary(raw_data$quantity)
summary(raw_data$total_spent)

# Potential clustering variables

numeric_data <- raw_data %>%
  select(price_per_unit, quantity, total_spent)

summary(numeric_data)
