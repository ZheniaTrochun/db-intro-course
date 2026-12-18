-- дропи
drop table if exists Review cascade;
drop table if exists Payment cascade;
drop table if exists Ride cascade;
drop table if exists Car cascade;
drop table if exists Car_model cascade;
drop table if exists Car_make cascade;
drop table if exists Car_class cascade;
drop table if exists Location cascade;
drop table if exists Driver cascade;
drop table if exists Passenger cascade;
drop type if exists DriverStatus;
drop type if exists RideStatus;
drop type if exists PaymentMethod;
drop type if exists PaymentStatus;

-- типи
create type DriverStatus as enum ('AVAILABLE', 'BUSY', 'OFFLINE');
create type RideStatus as enum ('REQUESTED', 'ACCEPTED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');
create type PaymentMethod as enum ('CASH', 'CARD');
create type PaymentStatus as enum ('PENDING', 'COMPLETED', 'FAILED');

-- таблиці
create table Passenger (
    passenger_id int generated always as identity primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    phone_number varchar(15) unique not null,
    email varchar(100) unique not null,
    rating decimal(3,2) default null check (rating is null or (rating >= 1.00 and rating <= 5.00)),
    created_at timestamp default now()
);

create table Driver (
    driver_id int generated always as identity primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    phone_number varchar(15) unique not null,
    email varchar(100) unique not null,
    license_number varchar(30) unique not null,
    rating decimal(3,2) default null check (rating is null or (rating >= 1.00 and rating <= 5.00)),
    status DriverStatus not null,
    created_at timestamp default now()
);

create table Car_class (
    car_class_id int generated always as identity primary key,
    car_class_name varchar(50) unique not null,
    base_fare decimal(10,2) not null check (base_fare > 0),
    price_per_km decimal(10,2) not null check (price_per_km > 0),
    price_per_minute decimal(10,2) not null check (price_per_minute > 0)
);

create table Car_make (
    make_id int generated always as identity primary key,
    make_name varchar(50) unique not null
);

create table Car_model (
    model_id int generated always as identity primary key,
    make_id int not null references Car_make(make_id),
    model_name varchar(50) not null,
    unique (make_id, model_name)
);

create table Car (
    car_id int generated always as identity primary key,
    car_class_id int not null references Car_class(car_class_id),
    model_id int not null references Car_model(model_id),
    license_plate varchar(15) unique not null,
    color varchar(30) not null
);

create table Location (
    location_id int generated always as identity primary key,
    address text unique not null
);

create table Ride (
    ride_id int generated always as identity primary key,
    passenger_id int not null references Passenger(passenger_id),
    requested_car_class_id int not null references Car_class(car_class_id),
    driver_id int references Driver(driver_id) default null,
    car_id int references Car(car_id) default null,
    pickup_location_id int not null references Location(location_id),
    dropoff_location_id int not null references Location(location_id),
    status RideStatus not null,
    distance_km decimal(6,2) default null check (distance_km is null or distance_km >= 0),
    price decimal(10,2) not null check (price >= 0),
    created_at timestamp not null default current_timestamp,
    accepted_at timestamp default null check (accepted_at is null or accepted_at >= created_at),
    started_at timestamp default null check (started_at is null or started_at >= accepted_at),
    finished_at timestamp default null check (finished_at is null or (finished_at > started_at and status = 'COMPLETED')),
    cancelled_at timestamp default null check (cancelled_at is null or (cancelled_at >= created_at and status = 'CANCELLED'))
);

create table Payment (
    payment_id int generated always as identity primary key,
    ride_id int not null references Ride(ride_id),
    amount decimal(10,2) not null check (amount >= 0),
    payment_method PaymentMethod not null,
    status PaymentStatus not null,
    transaction_reference varchar(255) default null,
    transaction_time timestamp not null default now(),
    check (status <> 'COMPLETED' or transaction_reference is not null),
    check (status <> 'COMPLETED' or amount > 0)
);

create table Review (
    review_id int generated always as identity primary key,
    ride_id int not null references Ride(ride_id),
    author_type varchar(20) not null check (author_type in ('PASSENGER', 'DRIVER')),
    rating smallint not null check (rating >= 1 and rating <= 5),
    review_comment text default null,
    created_at timestamp not null default now(),
    unique (ride_id, author_type)
);