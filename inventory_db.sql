CREATE DATABASE inventory_db;
USE inventory_db;

CREATE TABLE Categories (
    Category_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(50) NOT NULL,
    Description TEXT
);

CREATE TABLE Suppliers (
    Supplier_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(100),
    Address VARCHAR(255)
);

CREATE TABLE Products (
    Product_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Category_ID INT,
    Price DECIMAL(10, 2) NOT NULL,
    Stock_Level INT DEFAULT 0,
    Supplier_ID INT,
    FOREIGN KEY (Category_ID) REFERENCES Categories(Category_ID),
    FOREIGN KEY (Supplier_ID) REFERENCES Suppliers(Supplier_ID),
    INDEX idx_name (Name)
);

CREATE TABLE Customers (
    Customer_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(20)
);

CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT,
    Product_ID INT,
    Quantity INT NOT NULL,
    Order_Date DATE NOT NULL,
    Status ENUM('Pending', 'Completed', 'Cancelled') NOT NULL,
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID),
    INDEX idx_order_date (Order_Date)
);

CREATE TABLE Stock_Transactions (
    Transaction_ID INT PRIMARY KEY AUTO_INCREMENT,
    Product_ID INT,
    Quantity INT NOT NULL,
    Type ENUM('Restock', 'Sale') NOT NULL,
    Date DATE NOT NULL,
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
);

CREATE TABLE Warehouses (
    Warehouse_ID INT PRIMARY KEY AUTO_INCREMENT,
    Location VARCHAR(100) NOT NULL,
    Product_ID INT,
    Stock_Level INT DEFAULT 0,
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
);

CREATE TABLE Alerts (
    Alert_ID INT PRIMARY KEY AUTO_INCREMENT,
    Message VARCHAR(255) NOT NULL,
    Date DATE NOT NULL
);