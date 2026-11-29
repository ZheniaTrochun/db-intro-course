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