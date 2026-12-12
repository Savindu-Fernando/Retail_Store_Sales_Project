**Retail Store Sales Project**
**Data Standardisation and Data Types Report**

Group: Member 4  
GitHub Branch: member-4/standardisation  
R Script: 03_standardisation.R  

#### 1. Introduction
Identify data representation inconsistencies in the Retail Store Sales dataset and propose standardisation rules.

#### 2. Categorical Variable Inventory
- Total categorical variables: 8
- Variables: Transaction.ID, Customer.ID, Category, Item, Payment.Method, Location, Transaction.Date, Discount.Applied
- Observation: Item and Discount.Applied include blank strings (""). IDs and dates are stored as character.

#### 3. Inconsistent Spelling Investigation
- Columns with spelling inconsistencis: None
- Observation: No duplicate spellings or typos found; only blank strings ("") in Item and Discount.Applied need cleanup.

#### 4. Capitalisation Investigation
- Findings: Payment.Method (3), Location (2), and Category (8) have the same unique count in original and lowercase text.
- Observation: No casing duplicates, though category mixes title case and sentence ase.

#### 5. Whitespace Investigation
|Variable | Values with extra whitespace|
|:---|:---:
|Transaction.ID|0|
|Customer.ID| 0|
|Category|0|
|Item|0|
|Payment.Method|0|
|Location|0|
|Transaction.Date|0|
|Discount.Applied|0|

Observation: No leading or trailing whitespac found.

#### 6. Data-Type Investigation
|Column| Current Data Type | Appropriate?|
|:---|:---:|:---:
|Transaction.ID|character|Yes|
|Customer.ID|character|Yes|
|Category|character|No|
|Item|character|No|
|Price.Per.Unit|numeric|Yes|
|Quantity|numeric|Yes|
|Total.Spent|numeric|Yes|
|Payment.Method|character|No|
|Location|character|No|
|Transaction.Date|character|No|
|Discount.Applied|character|No|

Observation: Convert Category, Item, Payment.Method, and Location to factor, Transaction.Date to Date, and Discount.Applied to logical.

#### 7. Date-Format Investigation
- Original data type: character
- Observed date representation: YYYY-MM-DD
- Originally missing dates: 0
- Dates that failed parsing: 0
- Observation: Dates follow YYYY-MM-DD cleanly and should be converted to Date.

#### 8. Numerical Representation Investigation
| Variable | Current Data Type | Appropriate? |
| :--- | :---: | :---: |
| price_per_unit | numeric | Yes |
| quantity | numeric | Yes |
| total_spent | numeric | Yes |


Observation: Numerical columns are already stored as numeric.

#### 9. Proposed Standardisation Rules
1. Replace empty strings ("") with NA and keep spelling consistent.
2. Trim extra whitespace where needed.
3. Keep capitalisation consistent.
4. Convert categorical columns to factor and discount_applied to logical.
5. Keep numerical columns as numeric (or integer for counts).
6. Parse transaction_date as Date (%Y-%m-%d).
7. Keep original missing values separate from invalid/unparseable ones.

#### 10. Conclusion
The dataset has clean spelling, whitespace, date format, and numeric types, with main fixes needed for empty strings ("") and column data types (factor, Date, logical).

---
