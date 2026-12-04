SELECT CustomerID, FirstName, LastName, Email
FROM Customer;


SELECT RestaurantID, Name, CuisineType
FROM Restaurant
WHERE CuisineType = 'Seafood';


SELECT OrderID, Status, TotalAmount
FROM Orders
WHERE TotalAmount > 200;

---------------------------------------------

INSERT INTO Customer (FirstName, LastName, Phone, Email)
VALUES ('Bruce', 'Wayne', '+380991234567', 'bruce.wayne@gmail.com');

SELECT CustomerID, FirstName, LastName, Email
FROM Customer
WHERE Email = 'bruce.wayne@gmail.com';


INSERT INTO Dish (CategoryID, Name, Description, Price, IsAvailable)
VALUES (1, 'Gotham Burger', 'Classic burger with cheese', 185.00, TRUE);

SELECT DishID, Name, Price, IsAvailable
FROM Dish
WHERE Name = 'Gotham Burger';

---------------------------------------------

SELECT CustomerID, FirstName, LastName, Phone
FROM Customer
WHERE Email = 'bruce.wayne@gmail.com';

UPDATE Customer
SET Phone = '+380501112233'
WHERE Email = 'bruce.wayne@gmail.com';

SELECT CustomerID, FirstName, LastName, Phone
FROM Customer
WHERE Email = 'bruce.wayne@gmail.com';


SELECT OrderID, Status
FROM Orders
WHERE OrderID = 1;

UPDATE Orders
SET Status = 'Preparing'
WHERE OrderID = 1;

SELECT OrderID, Status
FROM Orders
WHERE OrderID = 1;

---------------------------------------------

SELECT CustomerID, FirstName, LastName, Email
FROM Customer
WHERE Email = 'bruce.wayne@gmail.com';

DELETE FROM Customer
WHERE Email = 'bruce.wayne@gmail.com';

SELECT CustomerID, FirstName, LastName, Email
FROM Customer
WHERE Email = 'bruce.wayne@gmail.com';