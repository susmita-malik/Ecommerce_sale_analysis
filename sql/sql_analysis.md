# SQL Analysis – Amazon E-Commerce Sales

## 1. Overview

SQL Server was used to perform in-depth analysis of Amazon E-Commerce sales data for 2022.

The objective was to answer business questions related to sales performance, product demand, customer behaviour, shipping operations, fulfilment performance, and business risks.

A total of five SQL scripts were created, progressing from fundamental business queries to advanced analytical techniques.

**Database:** Amazon Sales  
**Table:** `dbo.[Amazon Sales]`  
**Tool:** Microsoft SQL Server Management Studio (SSMS)

---

## 2. SQL Analysis Structure

The SQL analysis is divided into five levels.

### Level 1: Business Performance Fundamentals

**File:** `01_business_performance_fundamentals.sql`

Focused on understanding overall sales performance and basic business metrics.

Key analysis:
- Total unique orders.
- Total sales and quantity.
- Average sales amount.
- Top 5 revenue-generating categories.
- Top 10 product styles.
- Monthly sales trends.
- Order cancellation percentage.
- Most frequently ordered sizes.

**Business Objective:** Understand overall business performance and identify major revenue contributors.

### Level 2: Product & Customer Demand Analysis

**File:** `02_product_and_customer_demand_analysis.sql`

Focused on understanding product performance, customer demand, and product-related risks.

Key analysis:
- Top 10 SKUs by sales.
- High-quantity but low-value product styles.
- Average selling value per unit.
- Most demanded sizes across categories.
- Products with zero quantity but non-zero sales.
- Category-wise cancellation rates.
- Product return rates.
- Monthly demand consistency.

**Business Objective:** Identify high-performing products, understand demand patterns, and detect potential product-related issues.

### Level 3: Shipping & Operations Analysis

**File:** `03_shipping_and_operations_analysis.sql`

Focused on evaluating shipping methods, fulfilment performance, cancellations, and returns.

Key analysis:
- Cancellation rates by fulfilment method.
- Expedited vs Standard confirmed delivery rates.
- Average sales by shipping service level.
- Order volume by fulfilment method.
- City-wise cancellation rates.
- State-wise return percentages.
- Courier status distribution.
- Categories with high unshipped or cancelled orders.

**Business Objective:** Identify operational inefficiencies and opportunities to improve fulfilment and delivery performance.

### Level 4: Advanced Sales Analysis

**File:** `04_advanced_sales_analysis.sql`

Applied advanced SQL techniques to identify deeper business patterns.

Key analysis:
- Top 3 categories by monthly net sales.
- States contributing to 80% of total net sales.
- Products performing above their category average.
- Categories with declining sales for consecutive months.
- Product sales growth from April to June.
- Advanced ranking and sales contribution analysis.

**SQL Concepts Used:**
- Common Table Expressions (CTEs).
- Window Functions.
- DENSE_RANK().
- LAG().
- Aggregate Functions.
- Subqueries.
- Running Totals.

**Business Objective:** Discover sales patterns, identify growth opportunities, and support data-driven decisions.

### Level 5: Business Insights & Risk Analysis

**File:** `05_business_insights_and_risk_analysis.sql`

Focused on identifying business risks and evaluating customer and promotional performance.

Key analysis:
- Sales value associated with cancelled orders.
- High-sales categories with high cancellation rates.
- B2B vs Non-B2B order performance.
- Promotional vs Non-Promotional sales.
- States with high demand and cancellation rates.
- High-demand products with low cancellation rates.
- Sales concentration and business risk analysis.

**SQL Concepts Used:**
- CTEs.
- CASE Statements.
- Conditional Aggregation.
- Subqueries.
- Window Functions.
- NULLIF().
- Data Grouping and Filtering.

**Business Objective:** Translate analytical findings into actionable business recommendations.

---

## 3. Five Important SQL Queries

The following queries represent important business questions addressed in this project.

### Query 1: Top 5 Categories by Net Sales

**Business Question:** Which product categories generate the highest revenue?

```sql
SELECT TOP 5
    Category,
    SUM(Amount) AS Total_Sales
FROM dbo.[Amazon Sales]
WHERE Status NOT IN (
    'Cancelled',
    'Shipped - Returned to Seller',
    'Shipped - Returning to Seller'
)
GROUP BY Category
ORDER BY Total_Sales DESC;
```

**Business Value:** Helps identify the most profitable product categories and prioritize inventory and marketing activities.

### Query 2: Product Styles with High Quantity but Low Average Sales

**Business Question:** Which products have high demand but relatively low average sales amounts?

```sql
;WITH STYLE_ANALYSIS AS (
    SELECT
        Style,
        SUM(Qty) AS Total_Quantity,
        AVG(Amount) AS Avg_Amount
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN (
        'Cancelled',
        'Shipped - Returned to Seller',
        'Shipped - Returning to Seller'
    )
    GROUP BY Style
)
SELECT
    Style,
    Total_Quantity,
    Avg_Amount
FROM STYLE_ANALYSIS
WHERE Total_Quantity > (
    SELECT AVG(Total_Quantity)
    FROM STYLE_ANALYSIS
)
AND Avg_Amount < (
    SELECT AVG(Avg_Amount)
    FROM STYLE_ANALYSIS
)
ORDER BY Total_Quantity DESC;
```

**Business Value:** Helps identify high-demand products with relatively low average transaction amounts.

### Query 3: Confirmed Delivery Rate by Shipping Service

**Business Question:** Does Expedited shipping have a higher confirmed delivery rate than Standard shipping?

```sql
SELECT
    ship_service_level AS Shipping_Service_Level,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT CASE
        WHEN Status = 'Shipped - Delivered to Buyer'
        THEN Order_ID
    END) AS Delivered_Orders,
    CAST(
        COUNT(DISTINCT CASE
            WHEN Status = 'Shipped - Delivered to Buyer'
            THEN Order_ID
        END) * 100.0
        / NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(10,2)
    ) AS Confirmed_Delivery_Rate
FROM dbo.[Amazon Sales]
GROUP BY ship_service_level
ORDER BY Confirmed_Delivery_Rate DESC;
```

**Business Value:** Helps compare confirmed delivery performance across shipping service levels.

### Query 4: States Contributing to 80% of Net Sales

**Business Question:** Which states contribute to approximately 80% of total net sales?

```sql
;WITH STATE_SALES AS (
    SELECT
        UPPER(LTRIM(RTRIM(ship_state))) AS State,
        SUM(Amount) AS Total_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN (
        'Cancelled',
        'Shipped - Returned to Seller',
        'Shipped - Returning to Seller'
    )
    GROUP BY UPPER(LTRIM(RTRIM(ship_state)))
),
SALES_CONTRIBUTION AS (
    SELECT
        State,
        Total_Sales,
        SUM(Total_Sales) OVER (
            ORDER BY Total_Sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS Cumulative_Sales,
        SUM(Total_Sales) OVER () AS Overall_Sales
    FROM STATE_SALES
)
SELECT
    State,
    Total_Sales,
    CAST(
        Total_Sales * 100.0 / NULLIF(Overall_Sales, 0)
        AS DECIMAL(10,2)
    ) AS Sales_Percentage,
    CAST(
        Cumulative_Sales * 100.0 / NULLIF(Overall_Sales, 0)
        AS DECIMAL(10,2)
    ) AS Cumulative_Sales_Percentage
FROM SALES_CONTRIBUTION
WHERE Cumulative_Sales - Total_Sales < Overall_Sales * 0.80
ORDER BY Total_Sales DESC;
```

**Business Value:** Identifies major revenue-contributing states and supports regional sales planning.

### Query 5: B2B vs Non-B2B Sales Performance

**Business Question:** Are B2B orders more valuable than Non-B2B orders?

```sql
;WITH ORDER_VALUE AS (
    SELECT
        Order_ID,
        B2B,
        SUM(Amount) AS Total_Order_Value
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN (
        'Cancelled',
        'Shipped - Returned to Seller',
        'Shipped - Returning to Seller'
    )
    GROUP BY Order_ID, B2B
)
SELECT
    CASE
        WHEN B2B = 1 THEN 'B2B'
        ELSE 'Non-B2B'
    END AS Customer_Type,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    SUM(Total_Order_Value) AS Total_Sales,
    AVG(Total_Order_Value) AS Average_Order_Value
FROM ORDER_VALUE
GROUP BY B2B
ORDER BY Average_Order_Value DESC;
```

**Business Value:** Helps compare sales contribution and average order value between business and individual customers.

---

## 4. Key SQL Skills Demonstrated

| SQL Concept | Application |
|---|---|
| SELECT, WHERE | Data filtering and retrieval |
| GROUP BY | Category and product analysis |
| ORDER BY | Ranking sales performance |
| CASE WHEN | Conditional calculations |
| CTEs | Breaking complex queries into steps |
| Subqueries | Comparing values against averages |
| Window Functions | Ranking and cumulative analysis |
| DENSE_RANK() | Category-wise product ranking |
| LAG() | Month-over-month comparisons |
| NULLIF() | Preventing division-by-zero errors |
| Aggregate Functions | Sales, quantity and order calculations |

## 5. Net Sales Calculation

Net Sales was calculated by excluding cancelled and returned orders from the sales amount.

**Formula:**

Net Sales = SUM(Amount) for eligible orders.

The following statuses were excluded:
- Cancelled
- Shipped - Returned to Seller
- Shipped - Returning to Seller

Order counts and quantity counts were analysed separately according to the business question.

## 6. Key Learning Outcomes

Through this SQL analysis, I developed practical experience in:

- Writing business-focused SQL queries.
- Working with large e-commerce datasets.
- Applying CTEs and window functions.
- Performing product and sales analysis.
- Measuring cancellation and return rates.
- Analysing fulfilment and shipping performance.
- Converting business questions into analytical solutions.

---

**Project:** Amazon E-Commerce Sales Analysis  
**Data Period:** 2022  
**Database:** SQL Server  
**Tool:** SQL Server Management Studio (SSMS)
