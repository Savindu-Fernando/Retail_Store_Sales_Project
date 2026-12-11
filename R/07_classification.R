# 07_classification.R
# Data Modelling - Classification Investigation (Before data cleaning) #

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

# Investigate potential classification target

table(raw_data$discount_applied, useNA = "ifany")

prop.table(
  table(raw_data$discount_applied)
) * 100