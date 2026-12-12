# 1. Load Libraries
library(tidyverse)
library(janitor)


# 2. Load Cleaned Dataset
cleaned_data <- read.csv("data/retail_clean.csv")

cleaned_data <- janitor::clean_names(cleaned_data)


# 3. Identify Numerical and Categorical Variables
numeric_columns <- names(cleaned_data[sapply(cleaned_data, is.numeric)])

categorical_columns <- names(cleaned_data[sapply(cleaned_data,function(x) {is.character(x) || is.factor(x)})])
  
cat("\nNumerical Variables:\n")

print(numeric_columns)

cat("Categorical Variables:\n")
print(categorical_columns)


# 4. Convert Categorical Variables into Factors
prepared_data <- cleaned_data %>% mutate(across(all_of(categorical_columns),as.factor))
  
    
# 5. One-Hot Encoding
categorical_variables <- c("category","payment_method","location")

encoding_data <- prepared_data %>% select(any_of(categorical_variables))

encoded_data <- model.matrix(~ . - 1,data = encoding_data)

encoded_data <- as.data.frame(encoded_data)

# 6. Scale Numerical Variables
numerical_variables <- c(
  "price_per_unit",
  "quantity",
  "total_spent"
)

scaling_data <- prepared_data %>% select(all_of(numerical_variables))

scaled_data <- as.data.frame(scale(scaling_data))


# 7. Combine Encoded and Scaled Variables
model_prepared_data <- bind_cols(scaled_data,encoded_data)


# 8. Display Prepared Dataset
cat("\nPrepared Dataset Structure:\n")

str(model_prepared_data)

cat("\nPrepared Dataset Dimensions:\n")

print(dim(model_prepared_data))


# 9. Save Prepared Dataset
write.csv(model_prepared_data,"data/model_prepared.csv",row.names = FALSE)


# 10. Save Encoding and Scaling Information
encoding_report <- data.frame(Encoded_Variable = colnames(encoded_data))

write.csv(
  encoding_report,
  "report/encoding_report.csv",
  row.names = FALSE
)

scaling_report <- data.frame(
  Variable = numerical_variables,
  Mean = sapply(
    scaling_data,
    mean,
    na.rm = TRUE
  ),
  Standard_Deviation = sapply(
    scaling_data,
    sd,
    na.rm = TRUE
  )
)

write.csv(
  scaling_report,
  "report/scaling_report.csv",
  row.names = FALSE
)
