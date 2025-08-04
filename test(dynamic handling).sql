USE inventory_db;

-- Test Scenario 1: Order with insufficient stock (dynamic handling)
-- Setup: Set stock for Product_ID 1 (Wooden Desk) to 5 units
UPDATE Products SET Stock_Level = 5 WHERE Product_ID = 1;
UPDATE Warehouses SET Stock_Level = 5 WHERE Product_ID = 1 AND Warehouse_ID = 1;

-- Place order for 10 units (should succeed as Pending, with alert)
CALL PlaceOrder(1, 1, 10);
-- Verify order creation
SELECT * FROM Orders WHERE Order_ID = LAST_INSERT_ID();
-- Verify alert creation
SELECT * FROM Alerts WHERE Message LIKE '%Wooden Desk%';
-- Verify stock unchanged (Pending order)
SELECT Stock_Level FROM Products WHERE Product_ID = 1; -- Expect: 5 units

-- Test Scenario 2: Complete order with insufficient stock
-- Attempt to set order to Completed
SET @last_order_id = LAST_INSERT_ID();
UPDATE Orders SET Status = 'Completed' WHERE Order_ID = @last_order_id;
-- Expect: Error from trigger (Insufficient stock for product)
-- Verify stock unchanged
SELECT Stock_Level FROM Products WHERE Product_ID = 1; -- Expect: 5 units

-- Test Scenario 3: Restock and complete order
-- Restock 10 units for Product_ID 1
CALL RestockProduct(1, 10, 1);
-- Verify stock update
SELECT Stock_Level FROM Products WHERE Product_ID = 1; -- Expect: 15 units
-- Retry setting order to Completed
UPDATE Orders SET Status = 'Completed' WHERE Order_ID = @last_order_id;
-- Verify stock deduction
SELECT Stock_Level FROM Products WHERE Product_ID = 1; -- Expect: 5 units
SELECT * FROM Stock_Transactions WHERE Product_ID = 1 AND Type = 'Sale';

-- Test Scenario 4: Order with sufficient stock
-- Place order for 3 units of Product_ID 2 (Bookshelf, stock = 15 from data.sql)
CALL PlaceOrder(1, 2, 3);
-- Verify order creation (Pending, no alert since stock is sufficient)
SELECT * FROM Orders WHERE Order_ID = LAST_INSERT_ID();
SELECT * FROM Alerts WHERE Message LIKE '%Bookshelf%'; -- Expect: No alert
-- Set to Completed
UPDATE Orders SET Status = 'Completed' WHERE Order_ID = LAST_INSERT_ID();
-- Verify stock deduction
SELECT Stock_Level FROM Products WHERE Product_ID = 2; -- Expect: 12 units