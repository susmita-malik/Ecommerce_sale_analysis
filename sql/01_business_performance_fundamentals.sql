/*
=============================================================
Business Performance Fundamentals
=============================================================
Project : Amazon Sales Analytics
Database: SQL Server (SSMS)
Table   : dbo.[Amazon Sales]

Description:
Core business metrics, including total orders, sales,
quantity sold,highset total sales by category,style,monthly
sales trend, top 10 styles and average sales amount.
Note:
Net sales queries exclude cancelled and returned orders.
Order and quantity counts include all orders.
=============================================================
*/

--What is the total number of unique orders
SELECT 
COUNT(DISTINCT Order_ID) AS TOTAL_UNIQUE_ORDERS
FROM dbo.[Amazon Sales]

--What is the total sales amount generated from all orders?
SELECT
SUM(Amount) AS Total_amount
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')

--What is the total quantity of products sold across all records?
SELECT
SUM(Qty) AS Total_quantity
FROM dbo.[Amazon Sales]

--What is the average sales amount per record for each order entry?
SELECT
AVG(Amount) AS AVG_amount
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')

--Which 5 product categories generate the highest total sales amount?
SELECT TOP 5
Category,
SUM(Amount) AS Total_amount
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY Category
ORDER BY SUM(Amount) DESC

--Which 10 product styles generate the highest total sales amount?
SELECT TOP 10
Style,
SUM(Amount) Total_amount
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY Style
ORDER BY SUM(Amount) DESC
--What percentage of total orders have been cancelled?
SELECT
    COUNT(DISTINCT CASE
        WHEN Status = 'Cancelled' THEN Order_ID
    END) * 100.0
    / NULLIF(COUNT(DISTINCT Order_ID), 0) AS Cancellation_Percentage
FROM dbo.[Amazon Sales];

--What is the monthly sales trend?
SELECT
EOMONTH(Date) AS MONTH_WISE,
SUM(Amount) AS total_sales
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY EOMONTH(Date)
ORDER BY SUM(Amount) DESC

--Which product sizes are ordered most frequently?
SELECT
Size,
COUNT(DISTINCT Order_id) AS frquently_orderditem
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY Size
ORDER BY COUNT(DISTINCT Order_id) DESC

--What is the average sales amount for each product category?
SELECT
Category,
AVG(Amount) AVG_amount
FROM dbo.[Amazon Sales]
WHERE Status NOT IN ('Cancelled', 'Shipped - Returned to Seller', 'Shipped - Returning to Seller')
GROUP BY Category
ORDER BY AVG(Amount) DESC
