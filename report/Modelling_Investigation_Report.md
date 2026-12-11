Retail Store Sales Project

Data Modelling Investigation Report
Group Member: 3
GitHub Branch: member-3/modelling
R Scripts: 06_regression.R, 07_classification.R, 08_clustering.R
________________________________________
1. Introduction
The purpose of this investigation was to explore and evaluate modelling techniques that could be applied to the Retail Store Sales dataset after data cleaning and preprocessing. Since the dataset had not yet been fully prepared, the focus was placed on understanding the available variables, identifying appropriate modelling approaches, and creating scripts that can be extended once the cleaned dataset becomes available.
The three modelling approaches investigated were:
•	Regression
•	Classification
•	Clustering
________________________________________
2. Regression Investigation
Objective
The objective of the regression investigation was to determine whether numerical variables within the dataset could be used to predict other numerical outcomes.
Variables Examined
•	Price Per Unit
•	Quantity
•	Total Spent
Potential Use Case
A regression model could be used to predict customer spending behaviour by analysing how different factors influence the total value of a transaction.
Observation
The dataset contains several numerical variables that appear suitable for regression analysis. However, model development should be performed after missing values and data inconsistencies have been addressed.
________________________________________
3. Classification Investigation
Objective
The objective of this investigation was to explore whether categorical variables could be predicted using transaction-related information.
Potential Target Variables
•	Product Category
•	Payment Method
•	Discount Applied
Potential Predictors
•	Price Per Unit
•	Quantity
•	Total Spent
•	Location
Observation
Classification techniques may help identify customer purchasing patterns and transaction characteristics. Decision Trees, Logistic Regression, and Random Forest models were identified as suitable techniques for future implementation.
________________________________________
4. Clustering Investigation
Objective
The clustering investigation focused on identifying natural groupings within the dataset without using predefined labels.
Variables Considered
•	Price Per Unit
•	Quantity
•	Total Spent
Potential Applications
•	Customer segmentation
•	Spending pattern analysis
•	Transaction behaviour analysis
Observation
K-Means Clustering was identified as an appropriate starting technique for grouping similar transactions and customer behaviours.
________________________________________
5. Script Development
Three modelling investigation scripts were created as part of this contribution:
Script	Purpose
06_regression.R	Regression investigation
07_classification.R	Classification investigation
08_clustering.R	Clustering investigation
These scripts provide a foundation for future model implementation once the dataset cleaning phase has been completed.
________________________________________
6. Challenges Encountered
A key challenge during this investigation was that the dataset had not yet been fully cleaned. As a result, the focus remained on analysing modelling feasibility rather than building final predictive models. This approach ensured that future model development can be performed using reliable and properly prepared data.
________________________________________
7. Conclusion
The modelling investigation identified several suitable techniques that can be applied to the Retail Store Sales dataset. Regression can support spending prediction, classification can predict transaction characteristics, and clustering can be used for customer segmentation. The scripts and findings produced during this phase establish a solid foundation for future modelling work after data preprocessing has been completed.

