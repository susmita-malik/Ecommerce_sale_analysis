/*
=============================================================
Business Insights & Risk Analysis
=============================================================
Project : Amazon Sales Analytics
Database: AmazonsalesDB
Table   : dbo.[Amazon Sales]

Description:
Analyses cancellations, B2B and promotional orders,
high-demand products, sales concentration and key
business risks to support decisions.

Note:
Net sales exclude cancelled and returned orders.
Cancellation and order counts include all orders.
Delivery rates count only 'Shipped - Delivered to Buyer'.
=============================================================
*/
--How much sales value is associated with cancelled orders?

SELECT
    COUNT(DISTINCT Order_ID) AS Total_Cancelled_Orders,

    SUM(CASE
        WHEN Status = 'Cancelled'
        THEN Amount
        ELSE 0
    END) AS Cancelled_Sales_Value

FROM dbo.[Amazon Sales]
WHERE Status = 'Cancelled';

--Which high-sales categories also have high cancellation rates?

;WITH CATEGORY_ANALYSIS AS (
    SELECT
        Category,
        SUM(CASE
            WHEN Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
            THEN Amount ELSE 0
        END) AS Total_Sales,
        COUNT(DISTINCT Order_ID) AS Total_Orders,
        COUNT(DISTINCT CASE WHEN Status = 'Cancelled' THEN Order_ID END) AS Cancelled_Orders,
        COUNT(DISTINCT CASE WHEN Status = 'Cancelled' THEN Order_ID END) * 100.0
            / NULLIF(COUNT(DISTINCT Order_ID), 0) AS Cancellation_Rate
    FROM dbo.[Amazon Sales]
    GROUP BY Category
)
SELECT
    Category,
    Total_Sales AS Net_Sales,
    Total_Orders,
    Cancelled_Orders,
    CAST(Cancellation_Rate AS DECIMAL(10,2)) AS Cancellation_Rate
FROM CATEGORY_ANALYSIS
WHERE Total_Sales > (SELECT AVG(Total_Sales) FROM CATEGORY_ANALYSIS)
  AND Cancellation_Rate > (SELECT AVG(Cancellation_Rate) FROM CATEGORY_ANALYSIS)
ORDER BY Total_Sales DESC;

--Are B2B orders more valuable than non-B2B orders?

WITH ORDER_VALUE AS (
    SELECT
        Order_ID,
        B2B,
        SUM(Amount) AS Total_Order_Value
    FROM dbo.[Amazon Sales]
   WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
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

--Do promotional orders have higher sales amounts than non-promotional orders?

;WITH ORDER_VALUE AS (
    SELECT
        Order_ID,
        MAX(CASE
            WHEN LTRIM(RTRIM(promotion_ids)) <> '' THEN 1
            ELSE 0
        END) AS Is_Promotional,
        SUM(Amount) AS Total_Order_Value
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY Order_ID
)
SELECT
    CASE WHEN Is_Promotional = 1 THEN 'Promotional Orders'
         ELSE 'Non-Promotional Orders'
    END AS Order_Type,
    COUNT(*) AS Total_Orders,
    SUM(Total_Order_Value) AS Total_Sales,
    AVG(Total_Order_Value) AS Average_Order_Value
FROM ORDER_VALUE
GROUP BY Is_Promotional
ORDER BY Average_Order_Value DESC;


--Which states have high order demand and high cancellation rates?

;WITH STATE_ANALYSIS AS (
    SELECT
        UPPER(LTRIM(RTRIM(ship_state))) AS State,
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
    GROUP BY UPPER(LTRIM(RTRIM(ship_state)))
)
SELECT
    State,
    Total_Orders,
    Cancelled_Orders,
    CAST(Cancellation_Rate AS DECIMAL(10,2)) AS Cancellation_Rate
FROM STATE_ANALYSIS
WHERE Total_Orders > (SELECT AVG(Total_Orders) FROM STATE_ANALYSIS)
  AND Cancellation_Rate > (SELECT AVG(Cancellation_Rate) FROM STATE_ANALYSIS)
ORDER BY Total_Orders DESC;

--Which high-demand, low-cancellation products could be considered for promotion?

WITH PRODUCT_ANALYSIS AS (
    SELECT
        SKU,
        SUM(Qty) AS Total_Quantity,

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
    GROUP BY SKU
)
SELECT
    SKU,
    Total_Quantity,
    Total_Orders,
    Cancelled_Orders,
    CAST(Cancellation_Rate AS DECIMAL(10,2)) AS Cancellation_Rate

FROM PRODUCT_ANALYSIS

WHERE Total_Quantity > (
    SELECT AVG(Total_Quantity)
    FROM PRODUCT_ANALYSIS
)
AND Cancellation_Rate < (
    SELECT AVG(Cancellation_Rate)
    FROM PRODUCT_ANALYSIS
)

ORDER BY Total_Quantity DESC;

--What proportion of total net sales comes from the top 10 products?

;WITH PRODUCT_SALES AS (
    SELECT
        SKU,
        SUM(Amount) AS Total_Sales
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
    GROUP BY SKU
),
TOP_10_PRODUCTS AS (
    SELECT TOP 10
        SKU,
        Total_Sales
    FROM PRODUCT_SALES
    ORDER BY Total_Sales DESC
)
SELECT
    SUM(Total_Sales) AS Top_10_Product_Sales,
    (SELECT SUM(Total_Sales) FROM PRODUCT_SALES) AS Overall_Sales,
    CAST(
        SUM(Total_Sales) * 100.0
        / NULLIF((SELECT SUM(Total_Sales) FROM PRODUCT_SALES), 0)
        AS DECIMAL(10,2)
    ) AS Top_10_Sales_Percentage
FROM TOP_10_PRODUCTS;

--Which fulfilment and shipping combination has the highest confirmed delivery rate?
--Note: Only 'Shipped - Delivered to Buyer' counts as delivered.
--Orders marked 'Shipped' have no delivery confirmation, so Amazon and
--Merchant results should not be compared directly.

SELECT
    Fulfilment,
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
    ) AS Successful_Delivery_Rate

FROM dbo.[Amazon Sales]

GROUP BY
    Fulfilment,
    ship_service_level

ORDER BY Successful_Delivery_Rate DESC;

--What are the three biggest business risks in this dataset?
--Risks: cancellations, sales decline and dependence on top categories.

;WITH SALES AS (
    SELECT Category, [Date], Amount
    FROM dbo.[Amazon Sales]
    WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
),
TOP_2_CATEGORIES AS (
    SELECT TOP 2 SUM(Amount) AS Category_Sales
    FROM SALES
    GROUP BY Category
    ORDER BY SUM(Amount) DESC
)
SELECT
    CAST(
        (SELECT COUNT(DISTINCT CASE WHEN Status = 'Cancelled' THEN Order_ID END) * 100.0
                / NULLIF(COUNT(DISTINCT Order_ID), 0)
         FROM dbo.[Amazon Sales])
        AS DECIMAL(10,2)
    ) AS Cancellation_Rate,

    CAST(
        (SELECT (SUM(CASE WHEN MONTH([Date]) = 6 THEN Amount ELSE 0 END)
               - SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END)) * 100.0
               / NULLIF(SUM(CASE WHEN MONTH([Date]) = 4 THEN Amount ELSE 0 END), 0)
         FROM SALES)
        AS DECIMAL(10,2)
    ) AS April_To_June_Change_Percentage,

    CAST(
        (SELECT SUM(Category_Sales) FROM TOP_2_CATEGORIES) * 100.0
        / NULLIF((SELECT SUM(Amount) FROM SALES), 0)
        AS DECIMAL(10,2)
    ) AS Top_2_Category_Share;
