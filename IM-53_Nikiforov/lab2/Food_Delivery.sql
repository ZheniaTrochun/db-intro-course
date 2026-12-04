CREATE TABLE Customer (
    CustomerID SERIAL PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE
);


CREATE TABLE Restaurant (
    RestaurantID SERIAL PRIMARY KEY,
    Name VARCHAR(150) NOT NULL,
    CuisineType VARCHAR(100) NOT NULL,
    Address TEXT NOT NULL,
    Phone VARCHAR(20) NOT NULL
);


CREATE TABLE Courier (
    CourierID SERIAL PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    VehicleType VARCHAR(50) NOT NULL
);


CREATE TABLE Address (
    AddressID SERIAL PRIMARY KEY,
    CustomerID INTEGER NOT NULL,
    AddressDetails TEXT NOT NULL,

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
        ON DELETE CASCADE
);


CREATE TABLE Category (
    CategoryID SERIAL PRIMARY KEY,
    RestaurantID INTEGER NOT NULL,
    Name VARCHAR(100) NOT NULL,

    FOREIGN KEY (RestaurantID)
        REFERENCES Restaurant(RestaurantID)
        ON DELETE RESTRICT,

    UNIQUE (RestaurantID, Name)
);


CREATE TABLE Dish (
    DishID SERIAL PRIMARY KEY,
    CategoryID INTEGER NOT NULL,
    Name VARCHAR(150) NOT NULL,
    Description TEXT,
    Price NUMERIC(10, 2) NOT NULL CHECK (Price > 0),
    IsAvailable BOOLEAN NOT NULL DEFAULT TRUE,
    ImageURL TEXT,

    FOREIGN KEY (CategoryID)
        REFERENCES Category(CategoryID)
        ON DELETE RESTRICT
);


CREATE TABLE Orders (
    OrderID SERIAL PRIMARY KEY,
    CustomerID INTEGER NOT NULL,
    RestaurantID INTEGER NOT NULL,
    AddressID INTEGER NOT NULL,
    CourierID INTEGER,
    OrderDateTime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(20) NOT NULL DEFAULT 'Created',
    TotalAmount NUMERIC(12, 2) NOT NULL CHECK (TotalAmount >= 0),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
        ON DELETE RESTRICT,

    FOREIGN KEY (RestaurantID)
        REFERENCES Restaurant(RestaurantID)
        ON DELETE RESTRICT,

    FOREIGN KEY (AddressID)
        REFERENCES Address(AddressID)
        ON DELETE RESTRICT,

    FOREIGN KEY (CourierID)
        REFERENCES Courier(CourierID)
        ON DELETE SET NULL,

    CHECK (Status IN (
        'Created',
        'Preparing',
        'Ready',
        'Delivering',
        'Delivered',
        'Cancelled'
    ))
);


CREATE TABLE OrderItem (
    OrderItemID SERIAL PRIMARY KEY,
    OrderID INTEGER NOT NULL,
    DishID INTEGER NOT NULL,
    Quantity INTEGER NOT NULL CHECK (Quantity > 0),
    UnitPrice NUMERIC(10, 2) NOT NULL CHECK (UnitPrice >= 0),

    FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
        ON DELETE CASCADE,

    FOREIGN KEY (DishID)
        REFERENCES Dish(DishID)
        ON DELETE RESTRICT
);


CREATE TABLE Payment (
    PaymentID SERIAL PRIMARY KEY,
    OrderID INTEGER NOT NULL UNIQUE,
    Amount NUMERIC(12, 2) NOT NULL CHECK (Amount > 0),
    PaymentMethod VARCHAR(10) NOT NULL,
    PaymentStatus VARCHAR(10) NOT NULL DEFAULT 'Pending',
    PaymentDate TIMESTAMP,

    FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
        ON DELETE CASCADE,

    CHECK (PaymentMethod IN ('Card', 'Cash')),

    CHECK (PaymentStatus IN ('Pending', 'Paid', 'Failed'))
);


INSERT INTO Customer (FirstName, LastName, Phone, Email) VALUES
('Charli', 'XCX', '+380676767676', 'charlixcx@gmail.com'),
('Sabrina', 'Carpenter', '+380696969696', 'sabrinacarpenter@gmail.com'),
('Taylor', 'Swift', '+380503334455', 'taylorswift@gmail.com'),
('Ariana', 'Grande', '+380504675566', 'arianagrande@gmail.com'),
('Olivia', 'Rodrigo', '+380566776677', 'oliviarodrigo@gmail.com');

INSERT INTO Restaurant (Name, CuisineType, Address, Phone) VALUES
('Wayne Bistro', 'European', '12 Gotham Street', '+380671112233'),
('Daily Planet Cafe', 'American', '25 Central Avenue', '+380672223344'),
('Amazon Kitchen', 'Greek', '8 Paradise Road', '+380673334455'),
('Speedy Bites', 'Fast Food', '31 Metropolis Avenue', '+380674445566'),
('Atlantis Seafood', 'Seafood', '5 Ocean Boulevard', '+380675556677');

INSERT INTO Courier (FirstName, LastName, Phone, VehicleType) VALUES
('Will', 'Byers', '+380931112233', 'Bicycle'),
('Barbara', 'Gordon', '+380932223344', 'Scooter'),
('Millie', 'Bobby-Brown', '+380933334455', 'Car'),
('Hal', 'Jordan', '+380934445566', 'Bicycle'),
('Oliver', 'Queen', '+380935556677', 'Car');

INSERT INTO Address (CustomerID, AddressDetails) VALUES
(1, '15 Baker Street, Gotham City'),
(2, '221B Maple Avenue, Metropolis'),
(3, '8 Paradise Island, Themyscira'),
(4, '42 Central Street, Central City'),
(5, '7 Ocean Drive, Atlantis');

INSERT INTO Category (RestaurantID, Name) VALUES
(1, 'Main Courses'),
(1, 'Desserts'),
(2, 'Drinks'),
(3, 'Salads'),
(4, 'Burgers'),
(5, 'Seafood');

INSERT INTO Dish (CategoryID, Name, Description, Price, IsAvailable, ImageURL) VALUES
(1, 'Gotham Burger', 'Classic beef burger with fresh vegetables', 249.00, TRUE, NULL),
(2, 'Chocolate Cake', 'Chocolate dessert with vanilla cream', 159.00, TRUE, NULL),
(3, 'Planet Coffee', 'Freshly brewed black coffee', 89.00, TRUE, NULL),
(4, 'Amazon Salad', 'Fresh vegetable salad with feta cheese', 179.00, TRUE, NULL),
(5, 'Speedy Cheeseburger', 'Cheeseburger with cheddar cheese', 219.00, TRUE, NULL),
(6, 'Atlantis Shrimp', 'Shrimp served with lemon sauce', 329.00, TRUE, NULL);

INSERT INTO Orders (CustomerID, RestaurantID, AddressID, CourierID, OrderDateTime, Status, TotalAmount) VALUES
(1, 1, 1, 1, '2026-11-25 12:30:00', 'Delivered', 408.00),
(2, 2, 2, 2, '2026-11-25 13:15:00', 'Delivered', 89.00),
(3, 3, 3, 3, '2026-11-26 14:00:00', 'Delivering', 358.00),
(4, 4, 4, 4, '2026-11-26 18:45:00', 'Preparing', 219.00),
(5, 5, 5, 5, '2026-11-27 19:20:00', 'Created', 329.00);

INSERT INTO OrderItem (OrderID, DishID, Quantity, UnitPrice) VALUES
(1, 1, 1, 249.00),
(1, 2, 1, 159.00),
(2, 3, 1, 89.00),
(3, 4, 2, 179.00),
(4, 5, 1, 219.00),
(5, 6, 1, 329.00);

INSERT INTO Payment (OrderID, Amount, PaymentMethod, PaymentStatus, PaymentDate) VALUES
(1, 408.00, 'Card', 'Paid', '2026-11-25 12:35:00'),
(2, 89.00, 'Cash', 'Paid', '2026-11-25 13:40:00'),
(3, 358.00, 'Card', 'Pending', NULL),
(4, 219.00, 'Cash', 'Pending', NULL),
(5, 329.00, 'Card', 'Pending', NULL);