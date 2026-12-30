/*
=============================================================
Product & Customer Demand Analysis
=============================================================
Project : Amazon Sales Analytics
Database: AmazonsalesDB
Table   : dbo.[Amazon Sales]

Description:
Analyses product styles, categories and sizes, including
high-quantity but low-value styles, average selling value
per unit ,highest cancellation rates for prducts and return
to seller.

Note:
Net sales queries exclude cancelled and returned orders.
=============================================================
*/

--Which 10 SKUs generate the highest sales?

SELECT TOP 10
SKU,
SUM(Amount) AS Total_sales
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY SKU
ORDER BY SUM(Amount) DESC

--Which product styles have high quantities sold but low average sales amounts?

;WITH STYLE_ANALYSIS AS (
    SELECT
        Style,
        SUM(Qty) AS Total_Quantity,
        AVG(Amount) AS Avg_Amount
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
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

--Which product category has the highest average selling value per unit?

SELECT TOP 1
    Category,
    SUM(Amount) AS Total_Sales,
    SUM(Qty) AS Total_Quantity,
    SUM(Amount) / NULLIF(SUM(Qty), 0) AS Avg_Selling_Value_Per_Unit
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY Category
ORDER BY Avg_Selling_Value_Per_Unit DESC;

--Which product sizes contribute the most to each product category?

WITH SIZE_ANALYSIS AS (
    SELECT
        Category,
        Size,
        SUM(Qty) AS Total_Quantity
    FROM dbo.[Amazon Sales]
    GROUP BY Category, Size
),
SIZE_RANKING AS (
    SELECT
        Category,
        Size,
        Total_Quantity,
        DENSE_RANK() OVER(
            PARTITION BY Category
            ORDER BY Total_Quantity DESC
        ) AS SIZE_RANK
    FROM SIZE_ANALYSIS
)
SELECT
    Category,
    Size,
    Total_Quantity,
    SIZE_RANK
FROM SIZE_RANKING
WHERE SIZE_RANK = 1
ORDER BY Category;

--Which products have zero sales quantity but non-zero sales amounts?

SELECT
    SKU,
    SUM(Qty) AS Total_Quantity,
    SUM(Amount) AS Total_Sales
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY SKU
HAVING SUM(Qty) = 0
   AND SUM(Amount) > 0
ORDER BY Total_Sales DESC;

--Which product categories have the highest cancellation rates?

SELECT
    Category,
    COUNT(DISTINCT Order_ID) AS Total_Orders,

    COUNT(DISTINCT CASE
        WHEN Status = 'Cancelled'
        THEN Order_ID
    END) AS Cancelled_Orders,

    COUNT(DISTINCT CASE
        WHEN Status = 'Cancelled'
        THEN Order_ID
    END) * 100.0
    / NULLIF(COUNT(DISTINCT Order_ID), 0) AS Cancellation_Rate

FROM dbo.[Amazon Sales]
GROUP BY Category
ORDER BY Cancellation_Rate DESC;

--Which product styles have the highest return-to-seller rates?

SELECT
    Style,

    COUNT(DISTINCT Order_ID) AS Total_Orders,

    COUNT(DISTINCT CASE
        WHEN Status = 'Shipped - Returned to Seller'
        THEN Order_ID
    END) AS Returned_Orders,

    COUNT(DISTINCT CASE
        WHEN Status = 'Shipped - Returned to Seller'
        THEN Order_ID
    END) * 100.0
    / NULLIF(COUNT(DISTINCT Order_ID), 0) AS Return_Rate

FROM dbo.[Amazon Sales]
GROUP BY Style
ORDER BY Return_Rate DESC;

--Which product styles have the most consistent demand across months?
WITH MONTHLY_DEMAND AS (
    SELECT
        Style,
        EOMONTH(Date) AS Sales_Month,
        SUM(Qty) AS Monthly_Quantity
    FROM dbo.[Amazon Sales]
    GROUP BY
        Style,
        EOMONTH(Date)
),

ALL_MONTHS AS (
    SELECT DISTINCT
        EOMONTH(Date) AS Sales_Month
    FROM dbo.[Amazon Sales]
),

ALL_STYLES AS (
    SELECT DISTINCT Style
    FROM dbo.[Amazon Sales]
),

STYLE_MONTHS AS (
    SELECT
        S.Style,
        M.Sales_Month
    FROM ALL_STYLES S
    CROSS JOIN ALL_MONTHS M
),

COMPLETE_DEMAND AS (
    SELECT
        SM.Style,
        SM.Sales_Month,
        ISNULL(MD.Monthly_Quantity, 0) AS Monthly_Quantity
    FROM STYLE_MONTHS SM
    LEFT JOIN MONTHLY_DEMAND MD
        ON SM.Style = MD.Style
        AND SM.Sales_Month = MD.Sales_Month
),

CONSISTENCY AS (
    SELECT
        Style,
        AVG(CAST(Monthly_Quantity AS FLOAT)) AS Avg_Monthly_Demand,
        STDEV(CAST(Monthly_Quantity AS FLOAT)) AS Demand_Deviation
    FROM COMPLETE_DEMAND
    GROUP BY Style
)

SELECT
    Style,
    Avg_Monthly_Demand,
    Demand_Deviation,
    Demand_Deviation / NULLIF(Avg_Monthly_Demand, 0)
        AS Demand_Variation
FROM CONSISTENCY
WHERE Avg_Monthly_Demand > 0
ORDER BY Demand_Variation ASC;
