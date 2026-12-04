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

--------------------------------

SELECT Status, COUNT(*) AS OrdersCount
FROM Orders
GROUP BY Status;


SELECT Status, COUNT(*) AS OrdersCount
FROM Orders
GROUP BY Status
HAVING COUNT(*) > 1;

--------------------------------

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

--------------------------------

SELECT OrderID, TotalAmount
FROM Orders
WHERE TotalAmount > (
    SELECT AVG(TotalAmount)
    FROM Orders
);


SELECT r.Name AS RestaurantName,
    (
        SELECT COUNT(*)
        FROM Orders o
        WHERE o.RestaurantID = r.RestaurantID
    ) AS OrdersCount
FROM Restaurant r;


SELECT r.Name AS RestaurantName,
    SUM(o.TotalAmount) AS TotalSales
FROM Restaurant r
INNER JOIN Orders o
    ON r.RestaurantID = o.RestaurantID
GROUP BY r.RestaurantID, r.Name
HAVING SUM(o.TotalAmount) > (
    SELECT AVG(restaurant_sales)
    FROM (
        SELECT SUM(TotalAmount) AS restaurant_sales
        FROM Orders
        GROUP BY RestaurantID
    ) AS sales
);


SELECT r.Name AS RestaurantName,
    COUNT(o.OrderID) AS OrdersCount,
    COALESCE(SUM(o.TotalAmount), 0) AS TotalRevenue
FROM Restaurant r
LEFT JOIN Orders o
    ON r.RestaurantID = o.RestaurantID
GROUP BY r.RestaurantID, r.Name
ORDER BY TotalRevenue DESC;