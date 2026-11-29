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

SELECT c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customer c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID;

SELECT c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customer c
LEFT JOIN Orders o
    ON c.CustomerID = o.CustomerID;

SELECT d.Name AS DishName, cat.Name AS CategoryName
FROM Dish d
RIGHT JOIN Category cat
    ON d.CategoryID = cat.CategoryID;