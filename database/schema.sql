-- AlMedad Annateq Stationery Store Management System
-- COMP333 Phase 2 — initial relational schema (12 tables)
-- MySQL 8.0.16+ (CHECK constraints enforced)
-- Authoring branch: jana
--
-- Business rules that require Java/JDBC transaction logic:
--   * Every completed purchase has at least one PurchaseItem.
--   * Every completed sale has at least one SaleItem OR SaleService.
--   * Save invoice + items + inventory updates atomically.
--   * Prevent selling beyond available stock.
--   * Update Product.LastPurchasePrice from the latest recorded purchase.
--   * Restrict StockAdjustment to authenticated Managers.
--   * Opening stock is entered by a Manager for newly registered products.
--   * TotalAmount() is derived from invoice lines; not stored here.
--
-- IMPORTANT: This script resets the listed tables; run in a TEST database only.

CREATE DATABASE IF NOT EXISTS almedad_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE almedad_db;

-- Child tables must be dropped before their referenced parent tables.
DROP TABLE IF EXISTS SaleService;
DROP TABLE IF EXISTS SaleItem;
DROP TABLE IF EXISTS PurchaseItem;
DROP TABLE IF EXISTS StockAdjustment;
DROP TABLE IF EXISTS Sale;
DROP TABLE IF EXISTS Purchase;
DROP TABLE IF EXISTS Service;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS Warehouse;
DROP TABLE IF EXISTS Category;

-- 1. Category
CREATE TABLE Category (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 2. Warehouse
CREATE TABLE Warehouse (
    WarehouseID INT AUTO_INCREMENT PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL,
    Location VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- 3. Supplier
CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(150) NOT NULL,
    Phone VARCHAR(30),
    Address VARCHAR(255)
) ENGINE=InnoDB;

-- 4. Employee
CREATE TABLE Employee (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeName VARCHAR(150) NOT NULL,
    Username VARCHAR(80) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255) NOT NULL,
    Role VARCHAR(20) NOT NULL,
    CONSTRAINT chk_employee_role CHECK (Role IN ('Manager', 'Employee'))
) ENGINE=InnoDB;

-- 5. Service
CREATE TABLE Service (
    ServiceID INT AUTO_INCREMENT PRIMARY KEY,
    ServiceName VARCHAR(100) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    UnitType VARCHAR(20) NOT NULL,
    CONSTRAINT chk_service_price CHECK (UnitPrice >= 0),
    CONSTRAINT chk_service_unit CHECK (UnitType IN ('Page', 'Book', 'Item'))
) ENGINE=InnoDB;

-- 6. Product
CREATE TABLE Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(150) NOT NULL,
    LastPurchasePrice DECIMAL(10,2) NULL,
    SellingPrice DECIMAL(10,2) NOT NULL,
    CurrentQuantity INT NOT NULL DEFAULT 0,
    MinimumStockLevel INT NOT NULL DEFAULT 0,
    Barcode VARCHAR(100) NULL UNIQUE,
    Brand VARCHAR(100) NULL,
    Description TEXT NULL,
    CategoryID INT NOT NULL,
    WarehouseID INT NOT NULL,
    CONSTRAINT fk_product_category FOREIGN KEY (CategoryID)
        REFERENCES Category(CategoryID),
    CONSTRAINT fk_product_warehouse FOREIGN KEY (WarehouseID)
        REFERENCES Warehouse(WarehouseID),
    CONSTRAINT chk_product_last_purchase_price
        CHECK (LastPurchasePrice IS NULL OR LastPurchasePrice >= 0),
    CONSTRAINT chk_product_selling_price CHECK (SellingPrice >= 0),
    CONSTRAINT chk_product_quantity CHECK (CurrentQuantity >= 0),
    CONSTRAINT chk_product_min_stock CHECK (MinimumStockLevel >= 0)
) ENGINE=InnoDB;

-- 7. Purchase (one supplier per invoice)
CREATE TABLE Purchase (
    PurchaseID INT AUTO_INCREMENT PRIMARY KEY,
    PurchaseDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    SupplierID INT NOT NULL,
    CONSTRAINT fk_purchase_supplier FOREIGN KEY (SupplierID)
        REFERENCES Supplier(SupplierID)
) ENGINE=InnoDB;

-- 8. Sale (recorded by exactly one employee)
CREATE TABLE Sale (
    SaleID INT AUTO_INCREMENT PRIMARY KEY,
    SaleDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PaymentMethod VARCHAR(10) NOT NULL,
    EmployeeID INT NOT NULL,
    CONSTRAINT fk_sale_employee FOREIGN KEY (EmployeeID)
        REFERENCES Employee(EmployeeID),
    CONSTRAINT chk_sale_payment CHECK (PaymentMethod IN ('Cash', 'Card'))
) ENGINE=InnoDB;

-- 9. StockAdjustment (audit record of Manager's manual change)
CREATE TABLE StockAdjustment (
    AdjustmentID INT AUTO_INCREMENT PRIMARY KEY,
    OldQuantity INT NOT NULL,
    NewQuantity INT NOT NULL,
    AdjustmentDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Reason VARCHAR(255) NOT NULL,
    EmployeeID INT NOT NULL,
    ProductID INT NOT NULL,
    CONSTRAINT fk_adjustment_employee FOREIGN KEY (EmployeeID)
        REFERENCES Employee(EmployeeID),
    CONSTRAINT fk_adjustment_product FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID),
    CONSTRAINT chk_adjustment_old_quantity CHECK (OldQuantity >= 0),
    CONSTRAINT chk_adjustment_new_quantity CHECK (NewQuantity >= 0)
) ENGINE=InnoDB;

-- 10. PurchaseItem: Purchase M:N Product
CREATE TABLE PurchaseItem (
    PurchaseID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPurchasePrice DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (PurchaseID, ProductID),
    CONSTRAINT fk_purchase_item_purchase FOREIGN KEY (PurchaseID)
        REFERENCES Purchase(PurchaseID),
    CONSTRAINT fk_purchase_item_product FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID),
    CONSTRAINT chk_purchase_item_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_purchase_item_price CHECK (UnitPurchasePrice >= 0)
) ENGINE=InnoDB;

-- 11. SaleItem: Sale M:N Product
CREATE TABLE SaleItem (
    SaleID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitSellingPrice DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (SaleID, ProductID),
    CONSTRAINT fk_sale_item_sale FOREIGN KEY (SaleID)
        REFERENCES Sale(SaleID),
    CONSTRAINT fk_sale_item_product FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID),
    CONSTRAINT chk_sale_item_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_sale_item_price CHECK (UnitSellingPrice >= 0)
) ENGINE=InnoDB;

-- 12. SaleService: Sale M:N Service
CREATE TABLE SaleService (
    SaleID INT NOT NULL,
    ServiceID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (SaleID, ServiceID),
    CONSTRAINT fk_sale_service_sale FOREIGN KEY (SaleID)
        REFERENCES Sale(SaleID),
    CONSTRAINT fk_sale_service_service FOREIGN KEY (ServiceID)
        REFERENCES Service(ServiceID),
    CONSTRAINT chk_sale_service_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_sale_service_price CHECK (UnitPrice >= 0)
) ENGINE=InnoDB;

-- Sanity check: should return 12 tables.
SHOW TABLES;
