USE almedad_db;

INSERT INTO Category (CategoryID, CategoryName) VALUES
(1, 'Stationery'), (2, 'Gifts'), (3, 'Educational Toys');

INSERT INTO Warehouse (WarehouseID, WarehouseName, Location) VALUES
(1, 'Main Warehouse', 'Ramallah');

INSERT INTO Supplier (SupplierID, SupplierName, Phone, Address) VALUES
(1, 'Al Quds Supplies', '0599000001', 'Ramallah'),
(2, 'Palestine Stationery', '0599000002', 'Nablus'),
(3, 'Educational World', '0599000003', 'Jerusalem');

INSERT INTO Employee (EmployeeID, EmployeeName, Username, PasswordHash, Role) VALUES
(1, 'Sara Ahmad', 'sara', 'TEST_HASH_NOT_FOR_LOGIN_1', 'Manager'),
(2, 'Omar Ali', 'omar', 'TEST_HASH_NOT_FOR_LOGIN_2', 'Employee');

INSERT INTO Service (ServiceID, ServiceName, UnitPrice, UnitType) VALUES
(1, 'Printing', 0.50, 'Page'),
(2, 'Photocopying', 0.25, 'Page'),
(3, 'Binding', 5.00, 'Book');

INSERT INTO Product (ProductID, ProductName, LastPurchasePrice, SellingPrice, CurrentQuantity, MinimumStockLevel, Barcode, Brand, CategoryID, WarehouseID) VALUES
(1, 'Blue Pen', 1.00, 2.00, 50, 10, '100001', 'Bic', 1, 1),
(2, 'Notebook', 3.00, 5.00, 12, 15, '100002', 'Oxford', 1, 1),
(3, 'Pencil', 0.50, 1.00, 100, 20, '100003', 'Faber', 1, 1),
(4, 'Eraser', 0.50, 1.50, 5, 10, '100004', 'Faber', 1, 1),
(5, 'Gift Box', 5.00, 10.00, 25, 5, '100005', NULL, 2, 1),
(6, 'Puzzle', 10.00, 20.00, 12, 5, '100006', NULL, 3, 1);

INSERT INTO Purchase (PurchaseID, PurchaseDate, SupplierID) VALUES
(1, '2026-11-10 10:00:00', 1),
(2, '2026-11-15 12:30:00', 2),
(3, '2026-11-20 09:00:00', 3);

INSERT INTO PurchaseItem (PurchaseID, ProductID, Quantity, UnitPurchasePrice) VALUES
(1, 1, 20, 1.00), (1, 2, 15, 3.00),
(2, 3, 30, 0.50), (2, 4, 10, 0.50),
(3, 6, 5, 10.00);

INSERT INTO Sale (SaleID, SaleDate, PaymentMethod, EmployeeID) VALUES
(1, '2026-11-12 11:00:00', 'Cash', 1),
(2, '2026-11-18 14:30:00', 'Card', 2),
(3, '2026-11-25 10:15:00', 'Cash', 1);

INSERT INTO SaleItem (SaleID, ProductID, Quantity, UnitSellingPrice) VALUES
(1, 1, 5, 2.00), (1, 2, 2, 5.00),
(3, 3, 10, 1.00), (3, 5, 1, 10.00);

INSERT INTO SaleService (SaleID, ServiceID, Quantity, UnitPrice) VALUES
(2, 1, 20, 0.50), (2, 3, 1, 5.00),
(3, 2, 10, 0.25);

INSERT INTO StockAdjustment (AdjustmentID, OldQuantity, NewQuantity, AdjustmentDate, Reason, EmployeeID, ProductID) VALUES
(1, 8, 12, '2026-11-28 10:00:00', 'Inventory count correction', 1, 2);

SELECT 'Categories' AS Item, COUNT(*) AS Total FROM Category
UNION ALL SELECT 'Products', COUNT(*) FROM Product
UNION ALL SELECT 'Suppliers', COUNT(*) FROM Supplier
UNION ALL SELECT 'Sales', COUNT(*) FROM Sale
UNION ALL SELECT 'Purchases', COUNT(*) FROM Purchase
UNION ALL SELECT 'StockAdjustments', COUNT(*) FROM StockAdjustment;
