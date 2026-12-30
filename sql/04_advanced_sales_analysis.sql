

/*
=============================================================
Advanced Sales Analysis
=============================================================
Project : Amazon Sales Analytics
Database: AmazonsalesDB
Table   : dbo.[Amazon Sales]

Description:
Uses CTEs and window functions to analyse state sales
contribution, products above category average, sales
trends and growth, city order values and top sizes.

Note:
Sales amount queries exclude cancelled and returned orders.
Quantity counts include all orders.
=============================================================
*/

--Which are the top 3 categories by net sales in each month?
;WITH MONTHLY AS (
    SELECT EOMONTH([Date]) AS Sales_Month, Category, SUM(Amount) AS Net_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY EOMONTH([Date]), Category
),
RANKED AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY Sales_Month ORDER BY Net_Sales DESC) AS Sales_Rank
    FROM MONTHLY
)
SELECT * FROM RANKED
WHERE Sales_Rank <= 3
ORDER BY Sales_Month, Sales_Rank;

--Which states contribute to 80% of total net sales?

;WITH STATE_SALES AS (
    SELECT
        UPPER(LTRIM(RTRIM(ship_state))) AS State,
        SUM(Amount) AS Total_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY UPPER(LTRIM(RTRIM(ship_state)))
),
SALES_CONTRIBUTION AS (
    SELECT
        State,
        Total_Sales,
        SUM(Total_Sales) OVER (
            ORDER BY Total_Sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS Cumulative_Sales,
        SUM(Total_Sales) OVER () AS Overall_Sales
    FROM STATE_SALES
)
SELECT
    State,
    Total_Sales,
    CAST(Total_Sales * 100.0 / NULLIF(Overall_Sales, 0) AS DECIMAL(10,2)) AS Sales_Percentage,
    CAST(Cumulative_Sales * 100.0 / NULLIF(Overall_Sales, 0) AS DECIMAL(10,2)) AS Cumulative_Sales_Percentage
FROM SALES_CONTRIBUTION
WHERE Cumulative_Sales - Total_Sales < Overall_Sales * 0.80
ORDER BY Total_Sales DESC;

--Which products have net sales above their category average?

;WITH PRODUCT_SALES AS (
    SELECT
        Category,
        SKU,
        SUM(Amount) AS Total_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY Category, SKU
),
CATEGORY_AVERAGE AS (
    SELECT
        Category,
        AVG(Total_Sales) AS Avg_Category_Sales
    FROM PRODUCT_SALES
    GROUP BY Category
)
SELECT
    P.Category,
    P.SKU,
    P.Total_Sales,
    C.Avg_Category_Sales
FROM PRODUCT_SALES P
INNER JOIN CATEGORY_AVERAGE C
    ON P.Category = C.Category
WHERE P.Total_Sales > C.Avg_Category_Sales
ORDER BY P.Category, P.Total_Sales DESC;

--Which categories have declining net sales for two consecutive months?

;WITH MONTHLY_SALES AS (
    SELECT
        Category,
        EOMONTH([Date]) AS Sales_Month,
        SUM(Amount) AS Total_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
        AND [Date] >= '2022-04-01'
    GROUP BY Category, EOMONTH([Date])
),
SALES_COMPARISON AS (
    SELECT
        Category,
        Sales_Month,
        Total_Sales,
        LAG(Total_Sales, 1) OVER (PARTITION BY Category ORDER BY Sales_Month) AS Previous_Month_Sales,
        LAG(Total_Sales, 2) OVER (PARTITION BY Category ORDER BY Sales_Month) AS Two_Months_Ago_Sales
    FROM MONTHLY_SALES
)
SELECT
    Category,
    Two_Months_Ago_Sales,
    Previous_Month_Sales,
    Total_Sales AS Current_Month_Sales,
    Sales_Month
FROM SALES_COMPARISON
WHERE Total_Sales < Previous_Month_Sales
    AND Previous_Month_Sales < Two_Months_Ago_Sales
ORDER BY Category, Sales_Month;

--Which 10 products had the highest net sales growth from April to June?

SELECT TOP 10
    SKU,
    SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END) AS April_Sales,
    SUM(CASE WHEN MONTH([Date]) = 6 THEN Amount ELSE 0 END) AS June_Sales,
    SUM(CASE WHEN MONTH([Date]) = 6 THEN Amount ELSE 0 END)
      - SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END) AS Sales_Growth,
    CAST(
        (
            SUM(CASE WHEN MONTH([Date]) = 6 THEN Amount ELSE 0 END)
            - SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END)
        ) * 100.0
        / NULLIF(SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END), 0)
        AS DECIMAL(10,2)
    ) AS Growth_Percentage
FROM dbo.[Amazon Sales]
WHERE MONTH([Date]) IN (4, 6)
  AND YEAR([Date]) = 2022
  AND Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY SKU
HAVING SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END) > 0
ORDER BY Sales_Growth DESC;

--What is the cumulative net sales trend over time?

;WITH MONTHLY_SALES AS (
    SELECT
        EOMONTH([Date]) AS Sales_Month,
        SUM(Amount) AS Monthly_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY EOMONTH([Date])
)
SELECT
    Sales_Month,
    Monthly_Sales,
    SUM(Monthly_Sales) OVER (
        ORDER BY Sales_Month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Cumulative_Sales
FROM MONTHLY_SALES
ORDER BY Sales_Month;

--Which cities have an above-average order value? (minimum 100 orders)

;WITH CITY_ORDER_VALUE AS (
    SELECT
        UPPER(LTRIM(RTRIM(ship_city))) AS City,
        Order_ID,
        SUM(Amount) AS Order_Value
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY UPPER(LTRIM(RTRIM(ship_city))), Order_ID
),
CITY_AVERAGE AS (
    SELECT
        City,
        AVG(Order_Value) AS Avg_Order_Value
    FROM CITY_ORDER_VALUE
    GROUP BY City
    HAVING COUNT(*) >= 100
),
OVERALL_AVERAGE AS (
    SELECT AVG(Order_Value) AS Overall_Avg_Order_Value
    FROM CITY_ORDER_VALUE
)
SELECT
    C.City,
    C.Avg_Order_Value,
    O.Overall_Avg_Order_Value
FROM CITY_AVERAGE C
CROSS JOIN OVERALL_AVERAGE O
WHERE C.Avg_Order_Value > O.Overall_Avg_Order_Value
ORDER BY C.Avg_Order_Value DESC;

--which sizes are the top selling sizes within each category?

WITH SIZE_SALES AS (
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
        ROW_NUMBER() OVER (
            PARTITION BY Category
            ORDER BY Total_Quantity DESC
        ) AS Size_Rank
    FROM SIZE_SALES
)
SELECT
    Category,
    Size,
    Total_Quantity,
    Size_Rank
FROM SIZE_RANKING
WHERE Size_Rank = 1
ORDER BY Category;
