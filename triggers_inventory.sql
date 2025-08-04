USE inventory_db;

DELIMITER //

-- Trigger 1: Update stock in Products and log transaction after inserting an order
CREATE TRIGGER update_stock_after_order_insert
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    -- Check if there is enough stock before proceeding
    DECLARE current_stock INT;
    SELECT Stock_Level INTO current_stock FROM Products WHERE Product_ID = NEW.Product_ID;
    
    IF current_stock >= NEW.Quantity AND NEW.Status = 'Completed' THEN
        -- Update stock level in Products
        UPDATE Products
        SET Stock_Level = Stock_Level - NEW.Quantity
        WHERE Product_ID = NEW.Product_ID;
        
        -- Log the sale in Stock_Transactions
        INSERT INTO Stock_Transactions (Product_ID, Quantity, Type, Date)
        VALUES (NEW.Product_ID, NEW.Quantity, 'Sale', NEW.Order_Date);
    ELSEIF NEW.Status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for product';
    END IF;
END //

-- Trigger 2: Update stock in Products and log transaction after updating an order status
CREATE TRIGGER update_stock_after_order_update
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    DECLARE stock_change INT;
    DECLARE current_stock INT;
    
    -- If order status changes to 'Completed' from another status
    IF OLD.Status != 'Completed' AND NEW.Status = 'Completed' THEN
        SELECT Stock_Level INTO current_stock FROM Products WHERE Product_ID = NEW.Product_ID;
        IF current_stock >= NEW.Quantity THEN
            UPDATE Products
            SET Stock_Level = Stock_Level - NEW.Quantity
            WHERE Product_ID = NEW.Product_ID;
            
            INSERT INTO Stock_Transactions (Product_ID, Quantity, Type, Date)
            VALUES (NEW.Product_ID, NEW.Quantity, 'Sale', NEW.Order_Date);
        ELSE
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock for product after status update';
        END IF;
    -- If order status changes from 'Completed' to another status (e.g., Cancelled)
    ELSEIF OLD.Status = 'Completed' AND NEW.Status != 'Completed' THEN
        UPDATE Products
        SET Stock_Level = Stock_Level + OLD.Quantity
        WHERE Product_ID = OLD.Product_ID;
        
        INSERT INTO Stock_Transactions (Product_ID, Quantity, Type, Date)
        VALUES (OLD.Product_ID, OLD.Quantity, 'Restock', NEW.Order_Date);
    END IF;
END //

-- Trigger 3: Update stock in Products and log transaction after deleting an order
CREATE TRIGGER update_stock_after_order_delete
AFTER DELETE ON Orders
FOR EACH ROW
BEGIN
    -- Only restock if the order was Completed
    IF OLD.Status = 'Completed' THEN
        UPDATE Products
        SET Stock_Level = Stock_Level + OLD.Quantity
        WHERE Product_ID = OLD.Product_ID;
        
        INSERT INTO Stock_Transactions (Product_ID, Quantity, Type, Date)
        VALUES (OLD.Product_ID, OLD.Quantity, 'Restock', CURRENT_DATE());
    END IF;
END //

-- Trigger 4: Generate low stock alert after updating Products stock level
CREATE TRIGGER check_low_stock_after_update
AFTER UPDATE ON Products
FOR EACH ROW
BEGIN
    IF NEW.Stock_Level < 10 AND OLD.Stock_Level >= 10 THEN
        INSERT INTO Alerts (Message, Date)
        VALUES (CONCAT('Low stock for ', NEW.Name, ': ', NEW.Stock_Level, ' units remaining'), CURRENT_DATE());
    END IF;
END //

-- Trigger 5: Update stock in Warehouses after inserting a stock transaction
CREATE TRIGGER update_warehouse_after_transaction
AFTER INSERT ON Stock_Transactions
FOR EACH ROW
BEGIN
    DECLARE warehouse_count INT;
    -- Check if the product exists in any warehouse
    SELECT COUNT(*) INTO warehouse_count
    FROM Warehouses
    WHERE Product_ID = NEW.Product_ID;
    
    IF warehouse_count > 0 THEN
        IF NEW.Type = 'Restock' THEN
            -- Distribute restock equally across warehouses (simplified)
            UPDATE Warehouses
            SET Stock_Level = Stock_Level + (NEW.Quantity / warehouse_count)
            WHERE Product_ID = NEW.Product_ID;
        ELSEIF NEW.Type = 'Sale' THEN
            -- Reduce stock in warehouses (simplified, assumes equal distribution)
            UPDATE Warehouses
            SET Stock_Level = Stock_Level - (NEW.Quantity / warehouse_count)
            WHERE Product_ID = NEW.Product_ID AND Stock_Level >= (NEW.Quantity / warehouse_count);
        END IF;
    END IF;
END //

-- Trigger 6: Prevent negative stock levels in Products
CREATE TRIGGER prevent_negative_stock
BEFORE UPDATE ON Products
FOR EACH ROW
BEGIN
    IF NEW.Stock_Level < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock level cannot be negative';
    END IF;
END //

DELIMITER ;