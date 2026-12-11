# Retail Store Sales Project: Numerical Data Investigation

**Prepared by:** Isurindi\
**Script:** `04_transformations.R`\
**Branch:** `member-5/numerical-prep`

## 1. Introduction

This report summarises the numerical data investigation carried out in R
for the Retail Store Sales project. The objective was to identify
numerical variables, review their distributions and summary statistics,
check for invalid values, investigate potential outliers, and test
whether a log transformation could improve the distribution of
`total_spent`.

The dataset contains **12,575 observations**. The three numerical
variables identified were:

-   `price_per_unit`
-   `quantity`
-   `total_spent`

## 2. Numerical Summary

  Measure                  Price per unit   Quantity   Total spent
  ---------------------- ---------------- ---------- -------------
  Minimum                            5.00          1           5.0
  First quartile (Q1)               14.00          3          51.0
  Median                            23.00          6         108.5
  Mean                              23.37      5.536         129.7
  Third quartile (Q3)               33.50          8         192.0
  Maximum                           41.00         10         410.0
  Missing values (NAs)                609        604           604

The mean `total_spent` (129.7) is higher than its median (108.5). This
difference is consistent with the right-skewed pattern visible in the
histogram later in this report.

## 3. Invalid-Value Checks

The following checks were performed:

  Check                                Number of records
  ---------------------------------- -------------------
  Negative `price_per_unit` values                     0
  Negative `quantity` values                           0
  Zero `quantity` values                               0
  Negative `total_spent` values                        0

No records were found by these checks. However, the numerical columns
contain missing values: 609 in `price_per_unit`, and 604 each in
`quantity` and `total_spent`. These missing values should be considered
before further analysis or modelling.

## 4. Price-per-Unit Outlier Investigation

The Interquartile Range (IQR) method was applied to `price_per_unit`.

-   Q1 = **14.00**
-   Q3 = **33.50**
-   IQR = **19.50**
-   Lower boundary = **-15.25**
-   Upper boundary = **62.75**

The outlier filter returned **zero records** outside these boundaries.

![Figure 1. Boxplot of price per
unit](images/figure-1-price-per-unit-boxplot.png)

*Figure 1. Price Per Unit Outlier Investigation.*

The boxplot shows a median of approximately 23, with the middle 50% of
values between 14 and 33.5. The observed values range from 5 to 41. No
separate outlier points are visible, which is consistent with the IQR
result.

**Finding:** The IQR method did not identify any potential outliers in
`price_per_unit`. This does not prove that every record is correct; it
means no values fell outside the calculated IQR boundaries.

## 5. Quantity Outlier Visualisation

![Figure 2. Boxplot of quantity](images/figure-2-quantity-boxplot.png)

*Figure 2. Quantity Outlier Investigation.*

The quantity boxplot shows a median of 6, with the middle 50% of values
between 3 and 8. The observed values range from 1 to 10, and no separate
outlier points are visible.

**Scope note:** The supplied R output includes an IQR boundary
calculation and filtered outlier result only for `price_per_unit`. The
quantity boxplot provides a visual inspection, but an IQR calculation
and filtered outlier count for `quantity` were not included in the
supplied results. An IQR test for `total_spent` was also not supplied.

## 6. Distribution of Total Spent

![Figure 3. Histogram of original total
spent](images/figure-3-original-total-spent-histogram.png)

*Figure 3. Distribution of Total Spent (original values).*

The histogram shows a **positively (right) skewed distribution**. Most
transactions are concentrated at lower-to-middle spending values, while
fewer transactions extend towards higher spending amounts. The maximum
recorded `total_spent` is 410.

## 7. Log Transformation

The code applied `log1p()` to `total_spent`. This function calculates:

`log1p(x) = log(1 + x)`

![Figure 4. Histogram of log-transformed total
spent](images/figure-4-log-transformed-total-spent-histogram.png)

*Figure 4. Log Transformed Total Spent.*

Compared with the original histogram, the log-transformed histogram
appears more balanced and less strongly right-skewed. This suggests that
the transformation may be useful in later analysis where reducing
skewness is helpful. However, the histogram alone does not establish
that the transformed data is normally distributed.

The supplied code generated two histograms of the original `total_spent`
variable: "Distribution of Total Spent" and "Original Total Spent".
Since they display the same untransformed variable, this report includes
one of them to avoid duplication.

## 8. Key Findings

1.  Three numerical variables were identified: `price_per_unit`,
    `quantity`, and `total_spent`.
2.  Missing values are present in all three numerical columns: 609 in
    `price_per_unit`, and 604 each in `quantity` and `total_spent`.
3.  The invalid-value checks found no negative prices, negative
    quantities, zero quantities, or negative total-spent values.
4.  The IQR method found no `price_per_unit` values outside the
    calculated boundaries of -15.25 and 62.75.
5.  The price and quantity boxplots show no visible outlier points.
6.  The original `total_spent` distribution is right-skewed.
7.  The `log1p()` transformation makes the `total_spent` histogram
    appear more balanced and may be useful for subsequent analysis.

## 9. Recommended Next Steps

-   Review the missing values and agree as a team how they should be
    handled.
-   If required, calculate IQR boundaries and identify potential
    outliers separately for `quantity` and `total_spent`.
-   Investigate unusual records in their business context rather than
    automatically deleting them.
-   Compare analysis or model results using the original and
    log-transformed `total_spent` before choosing which representation
    to use.
-   Document any cleaning, exclusion, or transformation decisions.

## 10. Conclusion

The initial numerical investigation found no invalid values through the
checks performed and no IQR outliers in `price_per_unit`. The main
points requiring attention are the missing values and the right-skewed
`total_spent` distribution. The `log1p()` transformation appears to
reduce the skewness and can be considered for later analysis. Further
IQR checks for `quantity` and `total_spent` are still needed if the team
intends to complete outlier detection for all numerical variables.

------------------------------------------------------------------------

**Figure files:** The four plots are included in the `images` folder.
Keep that folder alongside this Markdown file so the images display
correctly.
