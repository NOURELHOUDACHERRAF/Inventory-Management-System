USE inventory_db;

-- Enable event scheduler for testing events
SET GLOBAL event_scheduler = ON;

-- Test Scenario 1: Order a product with insufficient stock
-- Setup: Set stock for Product_ID 1 (Wooden Desk) to 5 units
UPDATE Products SET Stock_Level = 5 WHERE Product_ID = 1;
UPDATE Warehouses SET Stock_Level = 5 WHERE Product_ID = 1 AND Warehouse_ID = 1;

-- Attempt to place an order for 10 units (should fail due to insufficient stock)
CALL PlaceOrder(1, 1, 10);
-- Expected: Error 'Insufficient stock for order'

-- Verify stock remains unchanged
SELECT Stock_Level FROM Products WHERE Product_ID = 1;
SELECT Stock_Level FROM Warehouses WHERE Product_ID = 1 AND Warehouse_ID = 1;

-- Test Scenario 2: Cancel an order and verify stock update
-- Setup: Place a valid order for 3 units of Product_ID 1 (Wooden Desk)
CALL PlaceOrder(1, 1, 3);
-- Update order to Completed to trigger stock deduction
UPDATE Orders SET Status = 'Completed' WHERE Order_ID = LAST_INSERT_ID();
-- Verify stock deduction
SELECT Stock_Level FROM Products WHERE Product_ID = 1; -- Expect: 2 units
SELECT * FROM Stock_Transactions WHERE Product_ID = 1 AND Type = 'Sale';

-- Cancel the order
CALL CancelOrder(LAST_INSERT_ID());
-- Verify stock restoration
SELECT Stock_Level FROM Products WHERE Product_ID = 1; -- Expect: 5 units
SELECT * FROM Stock_Transactions WHERE Product_ID = 1 AND Type = 'Restock';

-- Test Scenario 3: Restock a product via stored procedure
-- Restock 20 units for Product_ID 2 (Bookshelf) in Warehouse_ID 1
CALL RestockProduct(2, 20, 1);
-- Verify stock update
SELECT Stock_Level FROM Products WHERE Product_ID = 2; -- Expect: Previous + 20
SELECT Stock_Level FROM Warehouses WHERE Product_ID = 2 AND Warehouse_ID = 1;
SELECT * FROM Stock_Transactions WHERE Product_ID = 2 AND Type = 'Restock';

-- Performance Test 1: Insert 10,000 orders to simulate high volume
-- Create a stored procedure to insert 10,000 orders
DELIMITER //
CREATE PROCEDURE InsertBulkOrders()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_customer_id INT;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    
    START TRANSACTION;
    WHILE i <= 10000 DO
        -- Randomly select Customer_ID (1 to 10)
        SET v_customer_id = FLOOR(1 + RAND() * 10);
        -- Randomly select Product_ID (1 to 20)
        SET v_product_id = FLOOR(1 + RAND() * 20);
        -- Random quantity (1 to 5)
        SET v_quantity = FLOOR(1 + RAND() * 5);
        
        -- Insert order (Pending status to avoid immediate stock deduction)
        INSERT INTO Orders (Customer_ID, Product_ID, Quantity, Order_Date, Status)
        VALUES (v_customer_id, v_product_id, v_quantity, '2025-07-16', 'Pending');
        
        SET i = i + 1;
    END WHILE;
    COMMIT;
END //
DELIMITER ;

-- Execute bulk insert
CALL InsertBulkOrders();
-- Verify order count
SELECT COUNT(*) AS Order_Count FROM Orders;

-- Performance Test 2: Analyze query performance with EXPLAIN
-- Query: Monthly sales report by category (from search_report_queries.sql)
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

-- Query: Customer purchase trends (last 30 days)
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

-- Trigger Test 1: Verify update_stock_after_order trigger
-- Setup: Place a new order and set to Completed
CALL PlaceOrder(1, 3, 2); -- Order 2 units of Product_ID 3 (Leather Wallet)
SET @last_order_id = LAST_INSERT_ID();
UPDATE Orders SET Status = 'Completed' WHERE Order_ID = @last_order_id;
-- Verify stock deduction
SELECT Stock_Level FROM Products WHERE Product_ID = 3; -- Expect: Previous - 2
SELECT * FROM Stock_Transactions WHERE Product_ID = 3 AND Type = 'Sale';
-- Verify warehouse stock update
SELECT Stock_Level FROM Warehouses WHERE Product_ID = 3;

-- Trigger Test 2: Verify update_stock_after_order (cancellation)
-- Cancel the order
CALL CancelOrder(@last_order_id);
-- Verify stock restoration
SELECT Stock_Level FROM Products WHERE Product_ID = 3; -- Expect: Previous + 2
SELECT * FROM Stock_Transactions WHERE Product_ID = 3 AND Type = 'Restock';

-- Event Test: Verify check_low_stock event
-- Setup: Set low stock for Product_ID 4 (Sunglasses)
UPDATE Products SET Stock_Level = 8 WHERE Product_ID = 4;
-- Manually trigger the event for testing
CALL check_low_stock();
-- Verify alert creation
SELECT * FROM Alerts WHERE Message LIKE '%Sunglasses%';

-- Clean up: Drop temporary procedure
DROP PROCEDURE IF EXISTS InsertBulkOrders;