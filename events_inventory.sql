USE inventory_db;

DELIMITER //

-- Event 1: Check low stock levels daily and generate alerts
CREATE EVENT check_low_stock
ON SCHEDULE EVERY 1 DAY
STARTS '2025-07-17 00:00:00'
DO
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_product_id INT;
    DECLARE v_product_name VARCHAR(100);
    DECLARE v_stock_level INT;
    
    -- Cursor to iterate through low stock products
    DECLARE low_stock_cursor CURSOR FOR
        SELECT Product_ID, Name, Stock_Level
        FROM Products
        WHERE Stock_Level < 10;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Enable event scheduler if not already enabled
    SET GLOBAL event_scheduler = ON;
    
    -- Open cursor and process low stock products
    OPEN low_stock_cursor;
    
    read_loop: LOOP
        FETCH low_stock_cursor INTO v_product_id, v_product_name, v_stock_level;
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Insert alert for low stock
        INSERT INTO Alerts (Message, Date)
        VALUES (CONCAT('Low stock for ', v_product_name, ': ', v_stock_level, ' units remaining'), CURRENT_DATE());
    END LOOP;
    
    CLOSE low_stock_cursor;
END //

-- Event 2: Clean up old alerts (older than 30 days) weekly
CREATE EVENT cleanup_old_alerts
ON SCHEDULE EVERY 1 WEEK
STARTS '2025-07-20 02:00:00'
DO
BEGIN
    DELETE FROM Alerts
    WHERE Date < DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY);
END //

-- Event 3: Generate weekly top-selling products report
CREATE EVENT generate_weekly_sales_report
ON SCHEDULE EVERY 1 WEEK
STARTS '2025-07-20 03:00:00'
DO
BEGIN
    -- Create a temporary table to store the report
    CREATE TEMPORARY TABLE IF NOT EXISTS WeeklySalesReport (
        Product_ID INT,
        Product_Name VARCHAR(100),
        Category_Name VARCHAR(50),
        Total_Sold INT,
        Order_Count INT
    );
    
    -- Insert top 5 selling products into temporary table
    INSERT INTO WeeklySalesReport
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
        AND o.Order_Date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
    GROUP BY p.Product_ID, p.Name, c.Name
    ORDER BY Total_Sold DESC
    LIMIT 5;
    
    -- Note: The temporary table can be queried manually or exported by the application
    -- Temporary table is automatically dropped at session end
END //

-- Event 4: Archive old orders (older than 90 days) monthly
CREATE EVENT archive_old_orders
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-08-01 04:00:00'
DO
BEGIN
    -- Create an archive table if it doesn't exist
    CREATE TABLE IF NOT EXISTS Archived_Orders (
        Order_ID INT,
        Customer_ID INT,
        Product_ID INT,
        Quantity INT,
        Order_Date DATE,
        Status ENUM('Pending', 'Completed', 'Cancelled'),
        Archived_Date DATE,
        PRIMARY KEY (Order_ID)
    );
    
    -- Move old orders to archive table
    INSERT INTO Archived_Orders (Order_ID, Customer_ID, Product_ID, Quantity, Order_Date, Status, Archived_Date)
    SELECT Order_ID, Customer_ID, Product_ID, Quantity, Order_Date, Status, CURRENT_DATE()
    FROM Orders
    WHERE Order_Date < DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY);
    
    -- Delete archived orders from Orders table
    DELETE FROM Orders
    WHERE Order_Date < DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY);
END //

DELIMITER ;