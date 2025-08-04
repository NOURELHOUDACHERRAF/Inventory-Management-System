USE inventory_db;

-- Verify existing indexes
SHOW INDEX FROM Products;
-- Expected: idx_name on Products(Name), Primary Key on Product_ID
SHOW INDEX FROM Orders;
-- Expected: idx_order_date on Orders(Order_Date), Primary Key on Order_ID
SHOW INDEX FROM Categories;
-- Expected: Primary Key on Category_ID
SHOW INDEX FROM Suppliers;
-- Expected: Primary Key on Supplier_ID
SHOW INDEX FROM Customers;
-- Expected: Primary Key on Customer_ID
SHOW INDEX FROM Stock_Transactions;
-- Expected: Primary Key on Transaction_ID
SHOW INDEX FROM Warehouses;
-- Expected: Primary Key on Warehouse_ID
SHOW INDEX FROM Alerts;
-- Expected: Primary Key on Alert_ID

-- Search Query 1: Search products by name or category (partial match)
EXPLAIN
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    p.Price,
    p.Stock_Level,
    s.Name AS Supplier_Name
FROM Products p
JOIN Categories c ON p.Category_ID = c.Category_ID
LEFT JOIN Suppliers s ON p.Supplier_ID = p.Supplier_ID
WHERE p.Name LIKE '%desk%' OR c.Name LIKE '%Furniture%'
ORDER BY p.Name
LIMIT 10;

-- Optimization Notes for Search Query 1:
-- - Uses idx_name index on Products.Name for LIKE '%desk%'.
-- - JOIN with Categories uses Primary Key (Category_ID).
-- - LEFT JOIN with Suppliers handles nullable Supplier_ID.
-- - LIMIT 10 reduces result set size.
-- - EXPLAIN output: Expect index scan on idx_name, possible full scan on Categories if no index on Name (consider adding index if frequent).

-- Search Query 2: Find orders by customer name or date range
EXPLAIN
SELECT 
    o.Order_ID,
    c.Name AS Customer_Name,
    p.Name AS Product_Name,
    o.Quantity,
    o.Order_Date,
    o.Status
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
JOIN Products p ON o.Product_ID = p.Product_ID
WHERE c.Name LIKE '%Carter%' 
   OR o.Order_Date BETWEEN '2025-06-01' AND '2025-07-15'
ORDER BY o.Order_Date DESC
LIMIT 20;

-- Optimization Notes for Search Query 2:
-- - Uses idx_order_date on Orders.Order_Date for date range filter.
-- - JOIN with Customers and Products uses Primary Keys (Customer_ID, Product_ID).
-- - LIKE '%Carter%' on Customers.Name may cause full table scan (consider adding index on Customers.Name if frequent).
-- - LIMIT 20 reduces result set size.
-- - EXPLAIN output: Expect index range scan on idx_order_date, possible full scan on Customers.Name.

-- Search Query 3: Search stock transactions by product and type
EXPLAIN
SELECT 
    st.Transaction_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    st.Quantity,
    st.Type,
    st.Date
FROM Stock_Transactions st
JOIN Products p ON st.Product_ID = p.Product_ID
JOIN Categories c ON p.Category_ID = c.Category_ID
WHERE p.Name LIKE '%Notebook%' AND st.Type = 'Sale'
ORDER BY st.Date DESC
LIMIT 10;

-- Optimization Notes for Search Query 3:
-- - Uses idx_name on Products.Name for LIKE '%Notebook%'.
-- - JOIN with Stock_Transactions and Categories uses Primary Keys (Product_ID, Category_ID).
-- - Filter on st.Type uses ENUM, which is efficient.
-- - LIMIT 10 reduces result set size.
-- - EXPLAIN output: Expect index scan on idx_name, efficient joins on primary keys.

-- Report Query 1: Monthly sales report by category
EXPLAIN
SELECT 
    c.Name AS Category_Name,
    DATE_FORMAT(o.Order_Date, '%Y-%m') AS Month,
    COUNT(o.Order_ID) AS Order_Count,
    SUM(o.Quantity) AS Total_Units_Sold,
    SUM(o.Quantity * p.Price) AS Total_Revenue
FROM Orders o
JOIN Products p ON o.Product_ID = p.Product_ID
JOIN Categories c ON p.Category_ID = c.Category_ID
WHERE o.Status = 'Completed'
GROUP BY c.Name, DATE_FORMAT(o.Order_Date, '%Y-%m')
ORDER BY Month DESC, Total_Revenue DESC;

-- Optimization Notes for Report Query 1:
-- - Uses idx_order_date on Orders.Order_Date for efficient filtering and grouping.
-- - JOIN with Products and Categories uses Primary Keys (Product_ID, Category_ID).
-- - GROUP BY and ORDER BY are optimized by index on Order_Date.
-- - EXPLAIN output: Expect range scan on idx_order_date, efficient joins.

-- Report Query 2: Stock distribution across warehouses
EXPLAIN
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    COUNT(w.Warehouse_ID) AS Warehouse_Count,
    SUM(w.Stock_Level) AS Total_Warehouse_Stock,
    p.Stock_Level AS Total_Product_Stock
FROM Products p
JOIN Categories c ON p.Category_ID = c.Category_ID
LEFT JOIN Warehouses w ON p.Product_ID = w.Product_ID
GROUP BY p.Product_ID, p.Name, c.Name, p.Stock_Level
HAVING SUM(w.Stock_Level) != p.Stock_Level
ORDER BY p.Product_ID;

-- Optimization Notes for Report Query 2:
-- - LEFT JOIN with Warehouses handles products not in warehouses.
-- - JOIN with Categories uses Primary Key (Category_ID).
-- - GROUP BY and HAVING ensure discrepancies between Products and Warehouses stock are highlighted.
-- - EXPLAIN output: Expect possible full scan on Warehouses due to LEFT JOIN, efficient join on Categories.

-- Report Query 3: Customer purchase trends (last 30 days)
EXPLAIN
SELECT 
    c.Customer_ID,
    c.Name AS Customer_Name,
    COUNT(o.Order_ID) AS Order_Count,
    SUM(o.Quantity) AS Total_Units,
    SUM(o.Quantity * p.Price) AS Total_Spent
FROM Customers c
LEFT JOIN Orders o ON c.Customer_ID = o.Customer_ID
LEFT JOIN Products p ON o.Product_ID = p.Product_ID
WHERE o.Order_Date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
   AND o.Status = 'Completed'
GROUP BY c.Customer_ID, c.Name
ORDER BY Total_Spent DESC
LIMIT 10;

-- Optimization Notes for Report Query 3:
-- - Uses idx_order_date on Orders.Order_Date for date range filter.
-- - LEFT JOIN ensures all customers are included, even those without recent orders.
-- - JOIN with Products uses Primary Key (Product_ID).
-- - LIMIT 10 reduces result set size.
-- - EXPLAIN output: Expect range scan on idx_order_date, efficient joins.

-- Report Query 4: Recent alerts with product details
EXPLAIN
SELECT 
    a.Alert_ID,
    a.Message,
    a.Date,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    p.Stock_Level
FROM Alerts a
LEFT JOIN Products p ON a.Message LIKE CONCAT('%', p.Name, '%')
LEFT JOIN Categories c ON p.Category_ID = c.Category_ID
WHERE a.Date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
ORDER BY a.Date DESC
LIMIT 5;

-- Optimization Notes for Report Query 4:
-- - Uses LIKE with CONCAT for pattern matching in Alerts.Message (may cause full scan on Alerts).
-- - LEFT JOIN with Products and Categories handles cases where alert message may not match a product.
-- - Filter on a.Date uses no index (consider adding index on Alerts.Date if frequent).
-- - LIMIT 5 reduces result set size.
-- - EXPLAIN output: Expect possible full scan on Alerts, efficient joins on Products and Categories.
CREATE INDEX idx_customer_name ON Customers(Name);
CREATE INDEX idx_alert_date ON Alerts(Date);