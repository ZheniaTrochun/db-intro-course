DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS OrderItem;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Dish;
DROP TABLE IF EXISTS Category;
DROP TABLE IF EXISTS Address;
DROP TABLE IF EXISTS Courier;
DROP TABLE IF EXISTS Restaurant;
DROP TABLE IF EXISTS Customer;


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
        ON DELETE RESTRICT,
    
    UNIQUE (OrderID, DishID)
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