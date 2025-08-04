USE inventory_db;

-- View 1: TopSellingProducts
-- Purpose: Displays the top 10 products by total units sold in completed orders
CREATE VIEW TopSellingProducts AS
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    SUM(o.Quantity) AS Total_Sold,
    COUNT(o.Order_ID) AS Order_Count
FROM Products p
JOIN Orders o ON p.Product_ID = o.Product_ID
JOIN Categories c ON p.Category_ID = c.Category_ID
WHERE o.Status = 'Completed'
GROUP BY p.Product_ID, p.Name, c.Name
ORDER BY Total_Sold DESC
LIMIT 10;

-- View 2: LowStockProducts
-- Purpose: Lists products with stock levels below 10 units
CREATE VIEW LowStockProducts AS
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    p.Stock_Level,
    s.Name AS Supplier_Name
FROM Products p
JOIN Categories c ON p.Category_ID = c.Category_ID
LEFT JOIN Suppliers s ON p.Supplier_ID = s.Supplier_ID
WHERE p.Stock_Level < 10
ORDER BY p.Stock_Level ASC;

-- View 3: SupplierPerformance
-- Purpose: Summarizes supplier performance based on products and sales
CREATE VIEW SupplierPerformance AS
SELECT 
    s.Supplier_ID,
    s.Name AS Supplier_Name,
    COUNT(p.Product_ID) AS Product_Count,
    COALESCE(SUM(p.Stock_Level), 0) AS Total_Stock,
    COALESCE(SUM(o.Quantity), 0) AS Total_Sold
FROM Suppliers s
LEFT JOIN Products p ON s.Supplier_ID = p.Supplier_ID
LEFT JOIN Orders o ON p.Product_ID = o.Product_ID AND o.Status = 'Completed'
GROUP BY s.Supplier_ID, s.Name
ORDER BY Total_Sold DESC;

-- View 4: OrderSummary
-- Purpose: Provides a summary of orders with customer and product details
CREATE VIEW OrderSummary AS
SELECT 
    o.Order_ID,
    c.Name AS Customer_Name,
    p.Name AS Product_Name,
    cat.Name AS Category_Name,
    o.Quantity,
    o.Order_Date,
    o.Status,
    (o.Quantity * p.Price) AS Total_Value
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
JOIN Products p ON o.Product_ID = p.Product_ID
JOIN Categories cat ON p.Category_ID = cat.Category_ID
ORDER BY o.Order_Date DESC;

-- View 5: WarehouseStock
-- Purpose: Shows stock levels per product across all warehouses
CREATE VIEW WarehouseStock AS
SELECT 
    p.Product_ID,
    p.Name AS Product_Name,
    c.Name AS Category_Name,
    w.Warehouse_ID,
    w.Location AS Warehouse_Location,
    w.Stock_Level AS Warehouse_Stock,
    p.Stock_Level AS Total_Stock
FROM Products p
JOIN Categories c ON p.Category_ID = c.Category_ID
LEFT JOIN Warehouses w ON p.Product_ID = w.Product_ID
ORDER BY p.Product_ID, w.Warehouse_ID;

-- View 6: RecentAlerts
-- Purpose: Displays recent alerts (last 7 days) for low stock or other issues
CREATE VIEW RecentAlerts AS
SELECT 
    a.Alert_ID,
    a.Message,
    a.Date
FROM Alerts a
WHERE a.Date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
ORDER BY a.Date DESC;