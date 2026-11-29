SELECT COUNT(*) AS TotalOrders
FROM Orders;

SELECT SUM(TotalAmount) AS TotalRevenue
FROM Orders;

SELECT AVG(TotalAmount) AS AverageOrderAmount
FROM Orders;

SELECT
    MIN(TotalAmount) AS MinimumOrderAmount,
    MAX(TotalAmount) AS MaximumOrderAmount
FROM Orders;

SELECT Status, COUNT(*) AS OrdersCount
FROM Orders
GROUP BY Status;

SELECT Status, COUNT(*) AS OrdersCount
FROM Orders
GROUP BY Status
HAVING COUNT(*) > 1;