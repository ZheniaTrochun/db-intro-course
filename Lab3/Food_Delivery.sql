SELECT CustomerID, FirstName, LastName, Email
FROM Customer;

SELECT RestaurantID, Name, CuisineType
FROM Restaurant
WHERE CuisineType = 'Seafood';

SELECT OrderID, Status, TotalAmount
FROM Orders
WHERE TotalAmount > 200;

