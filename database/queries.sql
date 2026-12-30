USE almedad_db;

SELECT ProductName, SellingPrice, CurrentQuantity
FROM Product
WHERE CategoryID = 1;

SELECT ProductID, ProductName, SellingPrice, LastPurchasePrice, CurrentQuantity
FROM Product;

SELECT ProductID, ProductName, CurrentQuantity, MinimumStockLevel
FROM Product
WHERE CurrentQuantity < MinimumStockLevel;

SELECT P.ProductID, P.ProductName, P.CurrentQuantity, W.WarehouseName
FROM Product P JOIN Warehouse W ON P.WarehouseID = W.WarehouseID
WHERE W.WarehouseID = 1;

SELECT P.ProductID, P.ProductName
FROM Product P
WHERE NOT EXISTS (SELECT * FROM SaleItem SI WHERE SI.ProductID = P.ProductID);

SELECT C.CategoryID, C.CategoryName, COUNT(P.ProductID) AS TotalProducts
FROM Category C LEFT JOIN Product P ON C.CategoryID = P.CategoryID
GROUP BY C.CategoryID, C.CategoryName;

SELECT C.CategoryID, C.CategoryName
FROM Category C LEFT JOIN Product P ON C.CategoryID = P.CategoryID
GROUP BY C.CategoryID, C.CategoryName
HAVING COUNT(P.ProductID) = 0;

SELECT DISTINCT S.SupplierID, S.SupplierName, S.Phone
FROM Supplier S
JOIN Purchase PU ON S.SupplierID = PU.SupplierID
JOIN PurchaseItem PI ON PU.PurchaseID = PI.PurchaseID
WHERE PI.ProductID = 1;

SELECT PU.PurchaseID, PU.PurchaseDate, S.SupplierName, SUM(PI.Quantity * PI.UnitPurchasePrice) AS TotalAmount
FROM Purchase PU
JOIN Supplier S ON PU.SupplierID = S.SupplierID
JOIN PurchaseItem PI ON PU.PurchaseID = PI.PurchaseID
WHERE S.SupplierID = 1
GROUP BY PU.PurchaseID, PU.PurchaseDate, S.SupplierName;

SELECT S.SupplierID, S.SupplierName, SUM(PI.Quantity * PI.UnitPurchasePrice) AS TotalPurchases
FROM Supplier S
JOIN Purchase PU ON S.SupplierID = PU.SupplierID
JOIN PurchaseItem PI ON PU.PurchaseID = PI.PurchaseID
WHERE PU.PurchaseDate >= '2026-11-01' AND PU.PurchaseDate < '2026-12-01'
GROUP BY S.SupplierID, S.SupplierName;

SELECT PU.PurchaseID, PU.PurchaseDate, S.SupplierName
FROM Purchase PU JOIN Supplier S ON PU.SupplierID = S.SupplierID
WHERE PU.PurchaseDate >= '2026-11-01' AND PU.PurchaseDate < '2026-12-01'
ORDER BY PU.PurchaseDate;

SELECT COALESCE(SUM(PI.Quantity * PI.UnitPurchasePrice), 0) AS MonthlyPurchaseTotal
FROM Purchase PU JOIN PurchaseItem PI ON PU.PurchaseID = PI.PurchaseID
WHERE PU.PurchaseDate >= '2026-11-01' AND PU.PurchaseDate < '2026-12-01';

SELECT PU.PurchaseID, PU.PurchaseDate, P.ProductName, PI.Quantity, PI.UnitPurchasePrice
FROM Purchase PU
JOIN PurchaseItem PI ON PU.PurchaseID = PI.PurchaseID
JOIN Product P ON PI.ProductID = P.ProductID
WHERE PU.SupplierID = 1
ORDER BY PU.PurchaseDate;

SELECT P.ProductID, P.ProductName, SUM(PI.Quantity) AS TotalPurchasedQuantity
FROM Product P
JOIN PurchaseItem PI ON P.ProductID = PI.ProductID
JOIN Purchase PU ON PI.PurchaseID = PU.PurchaseID
WHERE PU.PurchaseDate >= '2026-11-01' AND PU.PurchaseDate < '2026-12-01'
GROUP BY P.ProductID, P.ProductName;

SELECT S.SaleID, S.SaleDate, S.PaymentMethod,
COALESCE((SELECT SUM(SI.Quantity * SI.UnitSellingPrice) FROM SaleItem SI WHERE SI.SaleID = S.SaleID), 0)
+ COALESCE((SELECT SUM(SS.Quantity * SS.UnitPrice) FROM SaleService SS WHERE SS.SaleID = S.SaleID), 0) AS TotalAmount
FROM Sale S
WHERE S.SaleDate >= '2026-11-01' AND S.SaleDate < '2026-12-01'
ORDER BY S.SaleDate;

SELECT COALESCE(SUM(T.Amount), 0) AS TotalSalesRevenue
FROM (
    SELECT S.SaleDate, SI.Quantity * SI.UnitSellingPrice AS Amount
    FROM Sale S JOIN SaleItem SI ON S.SaleID = SI.SaleID
    UNION ALL
    SELECT S.SaleDate, SS.Quantity * SS.UnitPrice AS Amount
    FROM Sale S JOIN SaleService SS ON S.SaleID = SS.SaleID
) T
WHERE T.SaleDate >= '2026-11-01' AND T.SaleDate < '2026-12-01';

SELECT T.PaymentMethod, SUM(T.Amount) AS TotalRevenue
FROM (
    SELECT S.PaymentMethod, SI.Quantity * SI.UnitSellingPrice AS Amount
    FROM Sale S JOIN SaleItem SI ON S.SaleID = SI.SaleID
    UNION ALL
    SELECT S.PaymentMethod, SS.Quantity * SS.UnitPrice AS Amount
    FROM Sale S JOIN SaleService SS ON S.SaleID = SS.SaleID
) T
GROUP BY T.PaymentMethod;

SELECT E.EmployeeID, E.EmployeeName, SUM(T.Amount) AS TotalRevenue
FROM Employee E
JOIN (
    SELECT S.EmployeeID, S.SaleDate, SI.Quantity * SI.UnitSellingPrice AS Amount
    FROM Sale S JOIN SaleItem SI ON S.SaleID = SI.SaleID
    UNION ALL
    SELECT S.EmployeeID, S.SaleDate, SS.Quantity * SS.UnitPrice AS Amount
    FROM Sale S JOIN SaleService SS ON S.SaleID = SS.SaleID
) T ON E.EmployeeID = T.EmployeeID
WHERE T.SaleDate >= '2026-11-01' AND T.SaleDate < '2026-12-01'
GROUP BY E.EmployeeID, E.EmployeeName;

SELECT P.ProductID, P.ProductName, SUM(SI.Quantity) AS TotalSoldQuantity
FROM Product P
JOIN SaleItem SI ON P.ProductID = SI.ProductID
JOIN Sale S ON SI.SaleID = S.SaleID
WHERE S.SaleDate >= '2026-11-01' AND S.SaleDate < '2026-12-01'
GROUP BY P.ProductID, P.ProductName
ORDER BY TotalSoldQuantity DESC;

SELECT C.CategoryID, C.CategoryName, SUM(SI.Quantity) AS TotalSoldQuantity
FROM Category C
JOIN Product P ON C.CategoryID = P.CategoryID
JOIN SaleItem SI ON P.ProductID = SI.ProductID
JOIN Sale S ON SI.SaleID = S.SaleID
WHERE S.SaleDate >= '2026-11-01' AND S.SaleDate < '2026-12-01'
GROUP BY C.CategoryID, C.CategoryName
ORDER BY TotalSoldQuantity DESC;

SELECT SV.ServiceID, SV.ServiceName, SUM(SS.Quantity * SS.UnitPrice) AS TotalServiceRevenue
FROM Service SV
JOIN SaleService SS ON SV.ServiceID = SS.ServiceID
JOIN Sale S ON SS.SaleID = S.SaleID
WHERE S.SaleDate >= '2026-11-01' AND S.SaleDate < '2026-12-01'
GROUP BY SV.ServiceID, SV.ServiceName;

SELECT SV.ServiceID, SV.ServiceName, SV.UnitType, SUM(SS.Quantity) AS TotalUnitsSold
FROM Service SV
JOIN SaleService SS ON SV.ServiceID = SS.ServiceID
JOIN Sale S ON SS.SaleID = S.SaleID
WHERE S.SaleDate >= '2026-11-01' AND S.SaleDate < '2026-12-01'
GROUP BY SV.ServiceID, SV.ServiceName, SV.UnitType;

SELECT S.SaleID, S.SaleDate, S.PaymentMethod
FROM Sale S
WHERE EXISTS (SELECT * FROM SaleItem SI WHERE SI.SaleID = S.SaleID)
AND EXISTS (SELECT * FROM SaleService SS WHERE SS.SaleID = S.SaleID);

SELECT SA.AdjustmentID, E.EmployeeName, P.ProductName, SA.OldQuantity, SA.NewQuantity, SA.AdjustmentDate, SA.Reason
FROM StockAdjustment SA
JOIN Employee E ON SA.EmployeeID = E.EmployeeID
JOIN Product P ON SA.ProductID = P.ProductID
WHERE E.EmployeeID = 1 AND E.Role = 'Manager'
ORDER BY SA.AdjustmentDate DESC;

SELECT ProductID, ProductName, CurrentQuantity, MinimumStockLevel,
(MinimumStockLevel - CurrentQuantity) AS UnitsNeeded
FROM Product
WHERE CurrentQuantity < MinimumStockLevel
ORDER BY UnitsNeeded DESC;
