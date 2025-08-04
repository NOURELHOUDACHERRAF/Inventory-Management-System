USE inventory_db;

-- Query 1: Retrieve all products with their categories and suppliers
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    s.Name AS Supplier_Name,
    p.Price,
    p.Stock_Level
FROM Products p
JOIN Categories c ON p.Category_ID = c.Category_ID
LEFT JOIN Suppliers s ON p.Supplier_ID = s.Supplier_ID
ORDER BY p.Name;

-- Query 2: List all pending orders with customer and product details
SELECT 
    o.Order_ID,
    c.Name AS Customer_Name,
    p.Name AS Product_Name,
    cat.Name AS Category_Name,
    o.Quantity,
    o.Order_Date,
    (o.Quantity * p.Price) AS Total_Value
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
JOIN Products p ON o.Product_ID = p.Product_ID
JOIN Categories cat ON p.Category_ID = cat.Category_ID
WHERE o.Status = 'Pending'
ORDER BY o.Order_Date DESC;

-- Query 3: Calculate total sales revenue by category
SELECT 
    c.Name AS Category_Name,
    COUNT(o.Order_ID) AS Order_Count,
    SUM(o.Quantity) AS Total_Units_Sold,
    SUM(o.Quantity * p.Price) AS Total_Revenue
FROM Orders o
JOIN Products p ON o.Product_ID = p.Product_ID
JOIN Categories c ON p.Category_ID = c.Category_ID
WHERE o.Status = 'Completed'
GROUP BY c.Name
ORDER BY Total_Revenue DESC;

-- Query 4: Identify products with low stock in specific warehouses
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    w.Location AS Warehouse_Location,
    w.Stock_Level AS Warehouse_Stock,
    p.Stock_Level AS Total_Stock
FROM Products p
JOIN Categories c ON p.Category_ID = c.Category_ID
JOIN Warehouses w ON p.Product_ID = w.Product_ID
WHERE w.Stock_Level < 5
ORDER BY w.Stock_Level ASC;

-- Query 5: Summarize customer order history
SELECT 
    c.Customer_ID,
    c.Name AS Customer_Name,
    c.Email,
    COUNT(o.Order_ID) AS Total_Orders,
    SUM(o.Quantity) AS Total_Units_Ordered,
    SUM(CASE WHEN o.Status = 'Completed' THEN o.Quantity * p.Price ELSE 0 END) AS Total_Spent
FROM Customers c
LEFT JOIN Orders o ON c.Customer_ID = o.Customer_ID
LEFT JOIN Products p ON o.Product_ID = p.Product_ID
GROUP BY c.Customer_ID, c.Name, c.Email
ORDER BY Total_Spent DESC;

-- Query 6: Track stock transaction history for a specific product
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
WHERE p.Product_ID = 1
ORDER BY st.Date DESC;

-- Query 7: List recent alerts with product details
SELECT 
    a.Alert_ID,
    a.Message,
    a.Date,
    p.Name AS Product_Name,
    c.Name AS Category_Name
FROM Alerts a
LEFT JOIN Products p ON a.Message LIKE CONCAT('%', p.Name, '%')
LEFT JOIN Categories c ON p.Category_ID = c.Category_ID
WHERE a.Date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
ORDER BY a.Date DESC;

-- Query 8: Find suppliers with no recent sales
SELECT 
    s.Supplier_ID,
    s.Name AS Supplier_Name,
    s.Contact,
    COUNT(p.Product_ID) AS Product_Count
FROM Suppliers s
LEFT JOIN Products p ON s.Supplier_ID = p.Supplier_ID
LEFT JOIN Orders o ON p.Product_ID = o.Product_ID 
    AND o.Status = 'Completed' 
    AND o.Order_Date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
WHERE o.Order_ID IS NULL
GROUP BY s.Supplier_ID, s.Name, s.Contact
ORDER BY s.Name;