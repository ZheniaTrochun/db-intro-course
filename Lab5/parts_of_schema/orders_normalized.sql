DROP VIEW IF EXISTS OrderTotals;
DROP TABLE IF EXISTS ItemQuantity;
DROP TABLE IF EXISTS Ingredient;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Customer;

CREATE TABLE Customer(
    CustomerID SERIAL PRIMARY KEY,
    UserName VARCHAR(50) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Street VARCHAR(100) NOT NULL,
    Building VARCHAR(10) NOT NULL,
    PhoneNumber VARCHAR(20) NOT NULL
);
CREATE TABLE Orders(
    OrderID SERIAL PRIMARY KEY,
    CustomerID INTEGER NOT NULL,
    OrderDate DATE NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID) 
);
CREATE TABLE Ingredient(
    IngredientID SERIAL PRIMARY KEY,
    CategoryID INTEGER NOT NULL,
    Name VARCHAR(50) NOT NULL,
    Price NUMERIC(8,2) NOT NULL CHECK(Price > 0),
    PackSize NUMERIC(8,3) NOT NULL CHECK(PackSize > 0),
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);
CREATE TABLE ItemQuantity(
    ItemQuantityID SERIAL PRIMARY KEY,
    OrderID INTEGER NOT NULL,
    IngredientID INTEGER NOT NULL,
    Quantity INTEGER NOT NULL CHECK(Quantity > 0),
    PriceAtOrder NUMERIC(8,2) NOT NULL CHECK(PriceAtOrder > 0),
    FOREIGN KEY(OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY(IngredientID) REFERENCES Ingredient(IngredientID),
    UNIQUE (OrderID, IngredientID)
);
CREATE VIEW OrderTotals AS
SELECT o.OrderID, o.CustomerID, o.OrderDate, SUM(PriceAtOrder * Quantity) AS totalamount
FROM Orders o
JOIN itemquantity iq ON iq.orderid = o.orderid
GROUP BY o.OrderID;

INSERT INTO Customer (UserName, City, Street, Building, PhoneNumber)
VALUES 
    ('Olena', 'Kyiv', 'Khreshchatyk', '1', '+380501112233'),
    ('Dmitro', 'Kyiv', 'Bankova', '1', '+380063322111'),
    ('Volodymir', 'Dnipro', 'Dynamo', '100', '+380072233111'),
    ('Anna', 'Lviv', 'Rynok', '5', '+380931234567'),
    ('Taras', 'Kharkiv', 'Sumska', '10', '+380672345678'),
    ('Iryna', 'Odesa', 'Derybasivska', '3', '+380983456789');

INSERT INTO Orders ( CustomerID, OrderDate)
VALUES
    (1, '2026-09-18'),
    (2, '2025-10-10'),
    (3, '2024-12-25'),
    (1, '2026-10-05'),
    (1, '2026-11-02'),
    (2, '2026-09-21'),
    (4, '2026-10-14'),
    (4, '2026-11-10'),
    (5, '2026-11-15');

INSERT INTO Ingredient (CategoryID, Name, Price, PackSize)
Values
    (1, 'Борошно Хуторок вищий сорт', 53.54, 1.5),
    (2, 'Цукор Повна Чаша білий кристалічний', 120.50, 0.8),
    (3, 'Масло Яготинське 72%', 130, 870),
    (4, 'Яйця курячі С1', 72.00, 10),
    (5, 'Молоко Яготинське 2.6%', 38.90, 900);

INSERT INTO ItemQuantity (OrderID, IngredientID, Quantity, PriceAtOrder)
Values
    (1, 2, 2, 120.50),
    (2, 3, 3, 130),
    (3, 1, 4, 53.54),
    (4, 1, 2, 53.54),
    (4, 4, 3, 72.00),
    (5, 5, 4, 38.90),
    (5, 2, 1, 120.50),
    (6, 3, 1, 130.00),
    (6, 5, 2, 38.90),
    (7, 1, 3, 53.54),
    (7, 2, 2, 120.50),
    (7, 4, 1, 72.00),
    (8, 3, 2, 130.00),
    (9, 4, 5, 72.00),
    (9, 5, 1, 38.90);