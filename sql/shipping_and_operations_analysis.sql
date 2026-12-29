/*
=============================================================
Shipping & Operations Analysis
=============================================================
Project : Amazon Sales Analytics
Database: AmazonsalesDB
Table   : dbo.[Amazon Sales]

Description:
Analyses shipping service levels, fulfilment methods,
courier status, cancellations and returns.

Note:
Order counts include cancelled and returned orders.
Sales amount queries exclude them.
=============================================================
*/

--Which fulfilment method (Amazon or Merchant) has the highest cancellation rate?

SELECT
    Fulfilment,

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
GROUP BY Fulfilment
ORDER BY Cancellation_Rate DESC;

--Does Expedited shipping have a higher confirmed delivery rate than Standard shipping?
--Note: Based only on 'Shipped - Delivered to Buyer' status.
--Orders marked only 'Shipped' are not counted as delivered.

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

--Which shipping service level has the highest confirmed delivery rate?
--Note: Only 'Shipped - Delivered to Buyer' is counted as delivered.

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
    ) AS Successful_Delivery_Rate

FROM dbo.[Amazon Sales]

GROUP BY ship_service_level

ORDER BY Successful_Delivery_Rate DESC;

--which shiiping service level has the highest avg sales amount?

SELECT TOP 1
ship_service_level,
AVG(Amount) AS Avg_sales_amount
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY ship_service_level
ORDER BY AVG(Amount) DESC

--Which fullfillment method handles the highest order volume
  
 SELECT TOP 1
 Fulfilment,
 COUNT( DISTINCT Order_ID) AS order_volume
 FROM dbo.[Amazon Sales]
 WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
 GROUP BY Fulfilment
 ORDER BY COUNT(Order_ID) DESC

 --Which cities have the highest cancellation rates? (minimum 100 orders)
  
SELECT
    UPPER(LTRIM(RTRIM(ship_city))) AS City,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT CASE WHEN Status = 'Cancelled' THEN Order_ID END) AS Cancelled_Orders,
    CAST(
        COUNT(DISTINCT CASE WHEN Status = 'Cancelled' THEN Order_ID END) * 100.0
        / NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(10,2)
    ) AS Cancellation_Rate
FROM dbo.[Amazon Sales]
GROUP BY UPPER(LTRIM(RTRIM(ship_city)))
HAVING COUNT(DISTINCT Order_ID) >= 100
ORDER BY Cancellation_Rate DESC;

--Which states have the highest returned order percentages? (minimum 100 orders)

SELECT
    UPPER(LTRIM(RTRIM(ship_state))) AS State,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT CASE WHEN Status = 'Shipped - Returned to Seller' THEN Order_ID END) AS Returned_Orders,
    CAST(
        COUNT(DISTINCT CASE WHEN Status = 'Shipped - Returned to Seller' THEN Order_ID END) * 100.0
        / NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(10,2)
    ) AS Return_Percentage
FROM dbo.[Amazon Sales]
GROUP BY UPPER(LTRIM(RTRIM(ship_state)))
HAVING COUNT(DISTINCT Order_ID) >= 100
ORDER BY Return_Percentage DESC;
 

--What percentage of orders are shipped, unshipped and cancelled according to courier status?

SELECT
    COALESCE(NULLIF(Courier_Status, ''), 'Unknown') AS Courier_Status_Label,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    CAST(
        COUNT(DISTINCT Order_ID) * 100.0
        / NULLIF(SUM(COUNT(DISTINCT Order_ID)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Order_Percentage
FROM dbo.[Amazon Sales]
GROUP BY Courier_Status
ORDER BY Order_Percentage DESC;

--Which categories have the highest share of unshipped or courier-cancelled orders?

SELECT
    Category,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT CASE
        WHEN Courier_Status IN ('Unshipped', 'Cancelled')
        THEN Order_ID
    END) AS Problem_Orders,
    CAST(
        COUNT(DISTINCT CASE
            WHEN Courier_Status IN ('Unshipped', 'Cancelled')
            THEN Order_ID
        END) * 100.0
        / NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(10,2)
    ) AS Problem_Order_Rate
FROM dbo.[Amazon Sales]
GROUP BY Category
ORDER BY Problem_Order_Rate DESC;
