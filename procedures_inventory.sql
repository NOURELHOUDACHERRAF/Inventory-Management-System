USE inventory_db;

DELIMITER //

-- Procedure 1: Restock a product
CREATE PROCEDURE RestockProduct(
    IN p_Product_ID INT,
    IN p_Quantity INT,
    IN p_Warehouse_ID INT
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_product_exists INT;
    
    -- Check if product exists
    SELECT COUNT(*) INTO v_product_exists 
    FROM Products 
    WHERE Product_ID = p_Product_ID;
    
    IF v_product_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';
    ELSEIF p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Restock quantity must be positive';
    ELSE
        -- Start transaction
        START TRANSACTION;
        
        -- Update stock in Products
        UPDATE Products
        SET Stock_Level = Stock_Level + p_Quantity
        WHERE Product_ID = p_Product_ID;
        
        -- Update stock in specified Warehouse (if provided)
        IF p_Warehouse_ID IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM Warehouses WHERE Warehouse_ID = p_Warehouse_ID AND Product_ID = p_Product_ID) THEN
                UPDATE Warehouses
                SET Stock_Level = Stock_Level + p_Quantity
                WHERE Warehouse_ID = p_Warehouse_ID AND Product_ID = p_Product_ID;
            ELSE
                -- Insert new warehouse entry if it doesn't exist
                INSERT INTO Warehouses (Location, Product_ID, Stock_Level)
                SELECT Location, p_Product_ID, p_Quantity
                FROM Warehouses WHERE Warehouse_ID = p_Warehouse_ID
                LIMIT 1;
            END IF;
        END IF;
        
        -- Log restock in Stock_Transactions
        INSERT INTO Stock_Transactions (Product_ID, Quantity, Type, Date)
        VALUES (p_Product_ID, p_Quantity, 'Restock', CURRENT_DATE());
        
        -- Commit transaction
        COMMIT;
    END IF;
END //

-- Modified Procedure: Place a new order (dynamic handling of insufficient stock)
CREATE PROCEDURE PlaceOrder(
    IN p_Customer_ID INT,
    IN p_Product_ID INT,
    IN p_Quantity INT
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_customer_exists INT;
    DECLARE v_product_exists INT;
    DECLARE v_product_name VARCHAR(100);
    
    -- Check if customer and product exist
    SELECT COUNT(*) INTO v_customer_exists 
    FROM Customers 
    WHERE Customer_ID = p_Customer_ID;
    
    SELECT COUNT(*) INTO v_product_exists 
    FROM Products 
    WHERE Product_ID = p_Product_ID;
    
    SELECT Name INTO v_product_name 
    FROM Products 
    WHERE Product_ID = p_Product_ID;
    
    IF v_customer_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer does not exist';
    ELSEIF v_product_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';
    ELSEIF p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order quantity must be positive';
    ELSE
        -- Check stock availability
        SELECT Stock_Level INTO v_current_stock 
        FROM Products 
        WHERE Product_ID = p_Product_ID;
        
        -- Insert order as Pending regardless of stock
        INSERT INTO Orders (Customer_ID, Product_ID, Quantity, Order_Date, Status)
        VALUES (p_Customer_ID, p_Product_ID, p_Quantity, CURRENT_DATE(), 'Pending');
        
        -- If stock is insufficient, create an alert
        IF v_current_stock < p_Quantity THEN
            INSERT INTO Alerts (Message, Date)
            VALUES (
                CONCAT('Insufficient stock for ', v_product_name, ': ', 
                       p_Quantity, ' ordered, ', v_current_stock, ' available. Restock needed.'),
                CURRENT_DATE()
            );
        END IF;
    END IF;
END //
-- Procedure 3: Generate report for top-selling products
CREATE PROCEDURE GetTopSellingProducts(
    IN p_Limit INT
)
BEGIN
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
    LIMIT p_Limit;
END //

-- Procedure 4: Generate report for supplier performance
CREATE PROCEDURE GetSupplierPerformance()
BEGIN
    SELECT 
        s.Supplier_ID,
        s.Name AS Supplier_Name,
        COUNT(p.Product_ID) AS Product_Count,
        SUM(p.Stock_Level) AS Total_Stock,
        COALESCE(SUM(o.Quantity), 0) AS Total_Sold
    FROM Suppliers s
    LEFT JOIN Products p ON s.Supplier_ID = p.Supplier_ID
    LEFT JOIN Orders o ON p.Product_ID = o.Product_ID AND o.Status = 'Completed'
    GROUP BY s.Supplier_ID, s.Name
    ORDER BY Total_Sold DESC;
END //

-- Procedure 5: Check low stock products
CREATE PROCEDURE CheckLowStock(
    IN p_Threshold INT
)
BEGIN
    SELECT 
        p.Product_ID,
        p.Name AS Product_Name,
        c.Name AS Category_Name,
        p.Stock_Level
    FROM Products p
    JOIN Categories c ON p.Category_ID = c.Category_ID
    WHERE p.Stock_Level < p_Threshold
    ORDER BY p.Stock_Level ASC;
END //

-- Procedure 6: Cancel an order
CREATE PROCEDURE CancelOrder(
    IN p_Order_ID INT
)
BEGIN
    DECLARE v_order_exists INT;
    DECLARE v_status VARCHAR(20);
    
    -- Check if order exists
    SELECT COUNT(*) INTO v_order_exists 
    FROM Orders 
    WHERE Order_ID = p_Order_ID;
    
    IF v_order_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order does not exist';
    ELSE
        -- Check current status
        SELECT Status INTO v_status 
        FROM Orders 
        WHERE Order_ID = p_Order_ID;
        
        IF v_status = 'Cancelled' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order is already cancelled';
        ELSE
            -- Update order status to Cancelled
            UPDATE Orders
            SET Status = 'Cancelled'
            WHERE Order_ID = p_Order_ID;
        END IF;
    END IF;
END //

DELIMITER ;