# Excel Data Cleaning & Preparation

## 1. Overview

As part of the Amazon E-Commerce Sales Analysis project, Microsoft Excel Power Query was used to clean, transform, and prepare the raw sales dataset for further analysis using SQL Server and Power BI.

The dataset contains Amazon sales transactions from 2022, including order details, product information, sales amounts, shipping details, fulfilment methods, and order statuses.

The main objective of this stage was to improve data quality and ensure that the dataset was suitable for accurate business analysis.

## 2. Data Cleaning Objectives

The key objectives of the data cleaning process were:

- Identify missing and inconsistent values.
- Check data types and column formats.
- Review duplicate records.
- Standardize column names.
- Prepare the dataset for SQL Server import.
- Maintain data consistency without losing meaningful information.

## 3. Data Quality Checks & Cleaning Activities

The following areas were reviewed during data preparation:

| Area | Cleaning Activity |
|---|---|
| Column Names | Reviewed column names for consistency and readability. |
| Data Types | Checked date, numeric, and text columns. |
| Missing Values | Identified null and blank values in important columns. |
| Duplicate Records | Reviewed duplicate records before deciding whether removal was appropriate. |
| Text Columns | Checked inconsistent text values and formatting. |
| Numeric Columns | Verified sales amount and quantity fields. |

## 4. Missing Values Handling

Missing values were reviewed based on their business meaning rather than removing all null records.

Some missing values can represent unavailable or non-applicable information.

Examples of columns reviewed:

- **promotion_ids:** Blank values may indicate that no promotion was associated with an order.
- **ship_postal_code:** Missing postal codes represent unavailable shipping location information.
- **Fulfilled By:** Missing values were reviewed in the context of fulfilment information.

The objective was to preserve valid sales records while avoiding unnecessary data loss.

## 5. Data Type Validation

Important columns were reviewed to ensure appropriate data types.

| Column | Expected Data Type |
|---|---|
| Order_ID | Text |
| Date | Date |
| Amount | Decimal Number |
| Qty | Whole Number |
| Category | Text |
| Style | Text |
| SKU | Text |
| promotion_ids | Text |
| ship_postal_code | Text |

Postal codes and product identifiers were treated as text to preserve their original formatting.

## 6. Data Preparation for SQL Server

After cleaning and transformation in Excel Power Query, the dataset was prepared for import into SQL Server Management Studio (SSMS).

Special attention was given to:

- Text column lengths to avoid truncation issues.
- Null values in shipping-related columns.
- Correct data types for numeric and date fields.
- Consistency between the cleaned dataset and SQL table structure.

## 7. Final Outcome

The Excel Power Query stage helped prepare the Amazon sales dataset for further analysis.

The cleaned data was subsequently used for:

- SQL-based business analysis.
- Sales and product performance analysis.
- Shipping and fulfilment analysis.
- Power BI dashboard development.

## 8. Tools Used

- Microsoft Excel
- Power Query
- SQL Server Management Studio (SSMS)

---

**Project:** Amazon E-Commerce Sales Analysis  
**Data Period:** 2022  
**Data Preparation Tool:** Microsoft Excel Power Query
