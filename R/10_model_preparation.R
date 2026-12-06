# =============================================================================
#  10_model_preparation.R
#  Member 6 : Pawara  -  Basic Data Preparation Investigation
#  Branch   : member-6/encoding-viz
#
#  Purpose  : Investigate the variable types in the Retail Store Sales dataset
#             and recommend basic preparation (encoding / scaling) before ML.
#             This script INVESTIGATES and RECOMMENDS only. It does not build
#             models and does not overwrite the raw data.
#
#  Input    : retail_raw.csv  (Kaggle "Retail Store Sales - Dirty for Data Cleaning")
#  Outputs  : report/phase2_preprocessing_proposal.csv   (main deliverable)
#             report/phase2_unique_missing_summary.csv
#             report/phase2_numeric_ranges.csv
#             visualisations/m6_*.png                     (charts)
#
#  Run: open Retail_Store_Sales_Project.Rproj, then  source("R/10_model_preparation.R")
#  Uses base R only - no packages to install.
# =============================================================================


# =============================================================================
# 0. SETUP - load data and standardise column names
# =============================================================================

# If the script is run from inside the R/ folder, move up to the project root
if (!file.exists("Retail_Store_Sales_Project.Rproj") &&
    file.exists("../Retail_Store_Sales_Project.Rproj")) {
  setwd("..")
}

# Look for the raw file in the usual places (first match wins)
candidate_paths <- c(
  "data/retail_raw.csv",
  "data/raw/retail_raw.csv",
  "retail_raw.csv",
  "../data/retail_raw.csv"
)
data_path <- candidate_paths[file.exists(candidate_paths)][1]
if (is.na(data_path)) {
  stop("retail_raw.csv not found. Put it in data/ or update candidate_paths.")
}

raw_data <- read.csv(
  data_path,
  stringsAsFactors = FALSE,
  na.strings = c("", "NA", "N/A", "NULL")   # blank cells become NA
)

# "Price Per Unit" / "Price.Per.Unit" -> "price_per_unit"
clean_names <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("^_|_$", "", x)
}
names(raw_data) <- clean_names(names(raw_data))

# Give the date and discount columns their proper types
if ("transaction_date" %in% names(raw_data)) {
  raw_data$transaction_date <- as.Date(raw_data$transaction_date)
}
if ("discount_applied" %in% names(raw_data)) {
  raw_data$discount_applied <- as.logical(raw_data$discount_applied)
}

# Output folders
dir.create("report", showWarnings = FALSE)
dir.create("visualisations", showWarnings = FALSE)

cat("\nDataset loaded from:", data_path, "\n")
cat("Rows:", nrow(raw_data), " | Columns:", ncol(raw_data), "\n\n")
str(raw_data)


# =============================================================================
# 1. IDENTIFY VARIABLE TYPES
# =============================================================================

# Identifier columns (unique codes, not real categories)
id_columns <- grep("_id$", names(raw_data), value = TRUE)

# Numerical columns
numeric_columns <- names(raw_data)[sapply(raw_data, is.numeric)]

# Categorical columns (text / factor), excluding identifiers
categorical_columns <- names(raw_data)[sapply(raw_data, function(x) {
  is.character(x) || is.factor(x)
})]
categorical_columns <- setdiff(categorical_columns, id_columns)

# Other types
date_columns    <- names(raw_data)[sapply(raw_data, inherits, "Date")]
logical_columns <- names(raw_data)[sapply(raw_data, is.logical)]

cat("\n================ 1. VARIABLE TYPES ================\n")
cat("\nNumerical Columns:\n");   print(numeric_columns)
cat("\nCategorical Columns:\n"); print(categorical_columns)
cat("\nIdentifier Columns:\n");  print(id_columns)
cat("\nDate Columns:\n");        print(date_columns)
cat("\nLogical (TRUE/FALSE) Columns:\n"); print(logical_columns)


# =============================================================================
# 2. COUNT UNIQUE VALUES (and missing values)
# =============================================================================

unique_counts  <- sapply(raw_data, function(x) length(unique(na.omit(x))))
missing_counts <- sapply(raw_data, function(x) sum(is.na(x)))

unique_missing_summary <- data.frame(
  Variable        = names(raw_data),
  R_Class         = sapply(raw_data, function(x) class(x)[1]),
  Unique_Values   = unique_counts,
  Missing_Values  = missing_counts,
  Missing_Percent = round(100 * missing_counts / nrow(raw_data), 2),
  row.names = NULL
)

cat("\n================ 2. UNIQUE & MISSING VALUES ================\n")
print(unique_missing_summary)

write.csv(unique_missing_summary,
          "report/phase2_unique_missing_summary.csv", row.names = FALSE)


# =============================================================================
# 3. INSPECT CATEGORICAL VALUES
# =============================================================================

cat("\n================ 3. CATEGORICAL VALUES ================\n")

for (col in categorical_columns) {
  n_levels <- length(unique(na.omit(raw_data[[col]])))
  cat("\n---", col, "(", n_levels, "unique values ) ---\n")
  if (n_levels <= 15) {
    # Small number of levels: show every value with its frequency
    print(sort(table(raw_data[[col]], useNA = "ifany"), decreasing = TRUE))
  } else {
    # Too many levels to list (e.g. item): show the first few only
    cat("Too many levels to list. First 10:\n")
    print(head(sort(unique(raw_data[[col]])), 10))
  }
}


# =============================================================================
# 4. NUMERICAL VALUE RANGES
# =============================================================================

cat("\n================ 4. NUMERICAL RANGES ================\n")
print(summary(raw_data[numeric_columns]))

numeric_ranges <- data.frame(
  Variable = numeric_columns,
  Min      = sapply(raw_data[numeric_columns], min,  na.rm = TRUE),
  Max      = sapply(raw_data[numeric_columns], max,  na.rm = TRUE),
  Mean     = round(sapply(raw_data[numeric_columns], mean, na.rm = TRUE), 2),
  Std_Dev  = round(sapply(raw_data[numeric_columns], sd,   na.rm = TRUE), 2),
  row.names = NULL
)
numeric_ranges$Range_Width <- numeric_ranges$Max - numeric_ranges$Min

cat("\nRange comparison:\n")
print(numeric_ranges)

cat("\nLargest range is", round(max(numeric_ranges$Range_Width) /
                                min(numeric_ranges$Range_Width), 1),
    "times the smallest range -> distance-based models (e.g. K-Means)",
    "would be dominated by the wide column unless scaled.\n")

write.csv(numeric_ranges, "report/phase2_numeric_ranges.csv", row.names = FALSE)


# =============================================================================
# 5. ENCODING & SCALING - small demonstrations (nothing is saved to the data)
# =============================================================================

cat("\n================ 5. ENCODING & SCALING DEMO ================\n")

# ---- 5a. One-hot encoding: how many new columns each variable would create
onehot_size <- sapply(c("category", "payment_method", "location"), function(col) {
  length(unique(na.omit(raw_data[[col]])))
})
cat("\nOne-hot encoding would create this many columns per variable:\n")
print(onehot_size)

# Example: one-hot encode payment_method (first 6 rows)
pm <- factor(raw_data$payment_method)
onehot_example <- model.matrix(~ pm - 1)          # -1 = keep all levels
colnames(onehot_example) <- levels(pm)
cat("\nOne-hot example (payment_method, first 6 rows):\n")
print(head(cbind(payment_method = as.character(pm[!is.na(pm)]),
                 as.data.frame(onehot_example)), 6))

# ---- 5b. Label encoding example (number per category)
cat("\nLabel encoding example (payment_method):\n")
print(data.frame(Category = levels(pm), Label = seq_along(levels(pm))))
cat("Note: label encoding implies an order (1 < 2 < 3) that does not exist",
    "for payment methods, so one-hot is safer for nominal variables.\n")

# ---- 5c. Scaling example: Min-Max vs Standardisation (z-score)
min_max <- function(x) (x - min(x, na.rm = TRUE)) /
                       (max(x, na.rm = TRUE) - min(x, na.rm = TRUE))

scaled_minmax <- as.data.frame(lapply(raw_data[numeric_columns], min_max))
scaled_z      <- as.data.frame(scale(raw_data[numeric_columns]))

cat("\nAfter Min-Max scaling (all columns now 0 to 1):\n")
print(summary(scaled_minmax))
cat("\nAfter Standardisation (all columns now mean 0, sd 1):\n")
print(round(sapply(scaled_z, function(x) c(mean = mean(x, na.rm = TRUE),
                                           sd   = sd(x,   na.rm = TRUE))), 3))


# =============================================================================
# 6. VISUALISATIONS (saved to visualisations/)
# =============================================================================

save_png <- function(file, expr, w = 900, h = 600) {
  png(file.path("visualisations", file), width = w, height = h, res = 110)
  on.exit(dev.off())
  expr
}

# 6a. Unique values per column (log scale - identifiers are huge)
save_png("m6_01_unique_values_per_column.png", {
  par(mar = c(5, 11, 3, 2))
  o <- order(unique_counts)
  barplot(unique_counts[o], horiz = TRUE, las = 1, log = "x",
          col = ifelse(names(unique_counts)[o] %in% id_columns,
                       "tomato", "steelblue"),
          main = "Unique values per column (log scale)",
          xlab = "Number of unique values")
  legend("bottomright", fill = c("tomato", "steelblue"),
         legend = c("Identifier", "Other"), bty = "n")
})

# 6b. Missing values per column
save_png("m6_02_missing_values_per_column.png", {
  par(mar = c(5, 11, 3, 2))
  o <- order(missing_counts)
  barplot(missing_counts[o], horiz = TRUE, las = 1, col = "orange",
          main = "Missing values per column", xlab = "Missing values")
})

# 6c. Frequency of each categorical variable to be one-hot encoded
save_png("m6_03_categorical_frequencies.png", {
  par(mfrow = c(1, 3), mar = c(12, 4, 3, 1))
  for (col in c("category", "payment_method", "location")) {
    barplot(sort(table(raw_data[[col]]), decreasing = TRUE),
            las = 2, col = "steelblue", main = col, cex.names = 0.8)
  }
}, w = 1400, h = 650)

# 6d. Raw vs scaled numeric columns - shows WHY scaling matters
save_png("m6_04_scaling_before_after.png", {
  par(mfrow = c(1, 3), mar = c(8, 4, 3, 1))
  boxplot(raw_data[numeric_columns], las = 2, col = "grey80",
          main = "Raw values")
  boxplot(scaled_minmax, las = 2, col = "lightgreen",
          main = "Min-Max scaled (0-1)")
  boxplot(scaled_z, las = 2, col = "lightblue",
          main = "Standardised (z-score)")
}, w = 1400, h = 600)


# =============================================================================
# 7. VARIABLE PREPARATION REPORT  (main deliverable)
# =============================================================================

preparation_lookup <- list(
  category         = c("Categorical (nominal)", "Investigate One-Hot Encoding",
                       "Few levels, no natural order"),
  payment_method   = c("Categorical (nominal)", "Investigate One-Hot Encoding",
                       "Target for classification; one-hot if used as input"),
  location         = c("Categorical (nominal)", "Investigate One-Hot Encoding",
                       "Only two levels -> a single 0/1 column is enough"),
  item             = c("Categorical (high cardinality)", "Exclude initially / review",
                       "Too many levels for one-hot; has missing values"),
  price_per_unit   = c("Numerical", "Investigate Scaling",
                       "Different range from quantity; has missing values"),
  quantity         = c("Numerical", "Investigate Scaling",
                       "Small range compared with total_spent"),
  total_spent      = c("Numerical", "Investigate Scaling",
                       "Widest range; = quantity x price_per_unit"),
  transaction_date = c("Date", "Derive day_of_week / month",
                       "Not used directly; calendar features for models"),
  discount_applied = c("Logical (TRUE/FALSE)", "Convert to 0/1; handle missing",
                       "Not needed initially for the planned models"),
  customer_id      = c("Identifier", "Identifier - Exclude from ordinary predictors",
                       "Unique code, not a meaningful category"),
  transaction_id   = c("Identifier", "Identifier - Exclude from ordinary predictors",
                       "Unique per row, carries no pattern")
)

report_vars <- intersect(names(preparation_lookup), names(raw_data))

preparation_report <- data.frame(
  Variable       = report_vars,
  Data_Type      = sapply(preparation_lookup[report_vars], `[`, 1),
  Unique_Values  = unique_counts[report_vars],
  Missing_Values = missing_counts[report_vars],
  Preparation    = sapply(preparation_lookup[report_vars], `[`, 2),
  Reason         = sapply(preparation_lookup[report_vars], `[`, 3),
  row.names = NULL
)

cat("\n================ 7. VARIABLE PREPARATION REPORT ================\n")
print(preparation_report, right = FALSE)
cat("\nThese are initial recommendations, not final decisions.",
    "Final preparation depends on the models Ashen selects.\n")

write.csv(preparation_report,
          "report/phase2_preprocessing_proposal.csv", row.names = FALSE)

cat("\nSaved files:\n")
print(c(list.files("report", pattern = "^phase2_.*\\.csv$", full.names = TRUE),
        list.files("visualisations", pattern = "^m6_", full.names = TRUE)))
