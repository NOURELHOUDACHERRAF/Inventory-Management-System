USE inventory_db;

-- Insert data into Categories
INSERT INTO Categories (Name, Description) VALUES
    ('Furniture', 'Home and office furniture items'),
    ('Accessories', 'Fashion accessories like bags and jewelry'),
    ('Stationery', 'Office and school supplies'),
    ('Kitchenware', 'Cooking and dining utensils'),
    ('Sports', 'Sporting goods and equipment');

-- Insert data into Suppliers
INSERT INTO Suppliers (Name, Contact, Address) VALUES
    ('WoodCraft Co.', 'info@woodcraft.com', '321 Timber Rd, Chicago, IL'),
    ('StyleAcc Ltd.', 'contact@styleacc.com', '654 Fashion St, Miami, FL'),
    ('PaperPlus', 'sales@paperplus.com', '987 Stationery Ave, Boston, MA'),
    ('KitchenMasters', 'support@kitchenmasters.com', '111 Cook Ln, Seattle, WA'),
    ('SportFit', 'orders@sportfit.com', '222 Active Blvd, Denver, CO'),
    ('FurniTrend', 'contact@furnitrend.com', '333 Oak St, Portland, OR'),
    ('TrendyAcc', 'info@trendyacc.com', '444 Jewel Dr, Austin, TX'),
    ('WriteWell', 'orders@writewell.com', '555 Pen Rd, New York, NY'),
    ('CookElite', 'sales@cookelite.com', '666 Chef Ave, Los Angeles, CA'),
    ('SportZone', 'support@sportzone.com', '777 Game St, San Francisco, CA');

-- Insert data into Products
INSERT INTO Products (Name, Description, Category_ID, Price, Stock_Level, Supplier_ID) VALUES
    ('Wooden Desk', 'Oak desk for office use', 1, 249.99, 20, 1),
    ('Bookshelf', '5-shelf wooden bookshelf', 1, 149.99, 15, 1),
    ('Leather Wallet', 'Genuine leather wallet', 2, 39.99, 50, 2),
    ('Sunglasses', 'Polarized sunglasses', 2, 79.99, 30, 2),
    ('Notebook Set', 'Pack of 3 spiral notebooks', 3, 9.99, 100, 3),
    ('Ballpoint Pens', 'Set of 10 pens', 3, 4.99, 200, 3),
    ('Frying Pan', 'Non-stick 10-inch frying pan', 4, 29.99, 40, 4),
    ('Cutlery Set', '16-piece stainless steel cutlery', 4, 59.99, 25, 4),
    ('Soccer Ball', 'Size 5 professional soccer ball', 5, 24.99, 60, 5),
    ('Yoga Mat', 'Non-slip yoga mat', 5, 19.99, 70, 5),
    ('Office Chair', 'Ergonomic office chair', 1, 199.99, 10, 6),
    ('Backpack', 'Water-resistant backpack', 2, 49.99, 40, 7),
    ('Highlighters', 'Pack of 5 highlighters', 3, 7.99, 150, 8),
    ('Coffee Mug', 'Ceramic 12oz coffee mug', 4, 12.99, 80, 9),
    ('Tennis Racket', 'Lightweight tennis racket', 5, 89.99, 20, 10),
    ('Dining Table', '6-seat wooden dining table', 1, 399.99, 8, 1),
    ('Necklace', 'Silver chain necklace', 2, 99.99, 25, 2),
    ('Sticky Notes', 'Pack of 500 sticky notes', 3, 5.99, 120, 3),
    ('Kettle', 'Electric 1.7L kettle', 4, 39.99, 30, 4),
    ('Basketball', 'Indoor/outdoor basketball', 5, 29.99, 50, 5);

-- Insert data into Customers
INSERT INTO Customers (Name, Email, Phone) VALUES
    ('Emily Carter', 'emily.carter@email.com', '555-0201'),
    ('Liam Thompson', 'liam.thompson@email.com', '555-0202'),
    ('Olivia White', 'olivia.white@email.com', '555-0203'),
    ('Noah Harris', 'noah.harris@email.com', '555-0204'),
    ('Sophia Lewis', 'sophia.lewis@email.com', '555-0205'),
    ('James Walker', 'james.walker@email.com', '555-0206'),
    ('Ava Martinez', 'ava.martinez@email.com', '555-0207'),
    ('William Young', 'william.young@email.com', '555-0208'),
    ('Isabella Allen', 'isabella.allen@email.com', '555-0209'),
    ('Ethan King', 'ethan.king@email.com', '555-0210');

-- Insert data into Orders
INSERT INTO Orders (Customer_ID, Product_ID, Quantity, Order_Date, Status) VALUES
    (1, 1, 1, '2025-06-15', 'Completed'),
    (1, 3, 2, '2025-06-16', 'Pending'),
    (2, 5, 4, '2025-06-17', 'Completed'),
    (2, 7, 1, '2025-06-18', 'Cancelled'),
    (3, 9, 3, '2025-06-19', 'Completed'),
    (3, 11, 1, '2025-06-20', 'Pending'),
    (4, 13, 2, '2025-06-21', 'Completed'),
    (4, 15, 1, '2025-06-22', 'Completed'),
    (5, 2, 1, '2025-06-23', 'Pending'),
    (5, 4, 2, '2025-06-24', 'Completed'),
    (6, 6, 5, '2025-06-25', 'Completed'),
    (6, 8, 1, '2025-06-26', 'Pending'),
    (7, 10, 2, '2025-06-27', 'Completed'),
    (7, 12, 1, '2025-06-28', 'Pending'),
    (8, 14, 1, '2025-06-29', 'Completed'),
    (8, 16, 1, '2025-06-30', 'Completed'),
    (9, 18, 3, '2025-07-01', 'Pending'),
    (9, 20, 2, '2025-07-02', 'Completed'),
    (10, 1, 1, '2025-07-03', 'Completed'),
    (10, 3, 1, '2025-07-04', 'Cancelled'),
    (1, 5, 2, '2025-07-05', 'Completed'),
    (2, 7, 1, '2025-07-06', 'Pending'),
    (3, 9, 1, '2025-07-07', 'Completed'),
    (4, 11, 2, '2025-07-08', 'Completed'),
    (5, 13, 1, '2025-07-09', 'Pending'),
    (6, 15, 1, '2025-07-10', 'Completed'),
    (7, 17, 1, '2025-07-11', 'Completed'),
    (8, 19, 2, '2025-07-12', 'Pending'),
    (9, 2, 1, '2025-07-13', 'Completed'),
    (10, 4, 2, '2025-07-14', 'Completed');

-- Insert data into Stock_Transactions
INSERT INTO Stock_Transactions (Product_ID, Quantity, Type, Date) VALUES
    (1, 30, 'Restock', '2025-06-10'),
    (1, 1, 'Sale', '2025-06-15'),
    (2, 20, 'Restock', '2025-06-10'),
    (2, 1, 'Sale', '2025-06-23'),
    (3, 60, 'Restock', '2025-06-11'),
    (3, 2, 'Sale', '2025-06-16'),
    (4, 40, 'Restock', '2025-06-11'),
    (4, 2, 'Sale', '2025-06-24'),
    (5, 120, 'Restock', '2025-06-12'),
    (5, 4, 'Sale', '2025-06-17'),
    (6, 250, 'Restock', '2025-06-12'),
    (6, 5, 'Sale', '2025-06-25'),
    (7, 50, 'Restock', '2025-06-13'),
    (7, 1, 'Sale', '2025-06-18'),
    (8, 30, 'Restock', '2025-06-13'),
    (8, 1, 'Sale', '2025-06-26'),
    (9, 80, 'Restock', '2025-06-14'),
    (9, 3, 'Sale', '2025-06-19'),
    (10, 100, 'Restock', '2025-06-14'),
    (10, 2, 'Sale', '2025-06-27'),
    (11, 15, 'Restock', '2025-06-15'),
    (11, 1, 'Sale', '2025-06-20'),
    (12, 50, 'Restock', '2025-06-15'),
    (12, 1, 'Sale', '2025-06-28'),
    (13, 200, 'Restock', '2025-06-16'),
    (13, 2, 'Sale', '2025-06-21'),
    (14, 35, 'Restock', '2025-06-16'),
    (14, 1, 'Sale', '2025-06-29'),
    (15, 25, 'Restock', '2025-06-17'),
    (15, 1, 'Sale', '2025-06-22'),
    (16, 10, 'Restock', '2025-06-17'),
    (16, 1, 'Sale', '2025-06-30'),
    (17, 30, 'Restock', '2025-06-18'),
    (17, 1, 'Sale', '2025-07-11'),
    (18, 150, 'Restock', '2025-06-18'),
    (18, 3, 'Sale', '2025-07-01'),
    (19, 40, 'Restock', '2025-06-19'),
    (19, 2, 'Sale', '2025-07-12'),
    (20, 70, 'Restock', '2025-06-19'),
    (20, 2, 'Sale', '2025-07-02'),
    (1, 10, 'Restock', '2025-06-20'),
    (2, 5, 'Restock', '2025-06-20'),
    (3, 10, 'Restock', '2025-06-21'),
    (4, 10, 'Restock', '2025-06-21'),
    (5, 20, 'Restock', '2025-06-22'),
    (6, 30, 'Restock', '2025-06-22'),
    (7, 10, 'Restock', '2025-06-23'),
    (8, 5, 'Restock', '2025-06-23'),
    (9, 10, 'Restock', '2025-06-24'),
    (10, 20, 'Restock', '2025-06-24');

-- Insert data into Warehouses
INSERT INTO Warehouses (Location, Product_ID, Stock_Level) VALUES
    ('Chicago Warehouse', 1, 15),
    ('Chicago Warehouse', 2, 10),
    ('Miami Warehouse', 3, 30),
    ('Miami Warehouse', 4, 20),
    ('Boston Warehouse', 5, 80),
    ('Boston Warehouse', 6, 150),
    ('Seattle Warehouse', 7, 30),
    ('Seattle Warehouse', 8, 15),
    ('Denver Warehouse', 9, 40),
    ('Denver Warehouse', 10, 50);

-- Insert data into Alerts
INSERT INTO Alerts (Message, Date) VALUES
    ('Low stock for Wooden Desk', '2025-07-01'),
    ('Low stock for Office Chair', '2025-07-02'),
    ('Low stock for Dining Table', '2025-07-03'),
    ('Low stock for Sunglasses', '2025-07-04'),
    ('Low stock for Kettle', '2025-07-05');