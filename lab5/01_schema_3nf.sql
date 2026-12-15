DROP TABLE IF EXISTS payment CASCADE;
DROP TABLE IF EXISTS ticket CASCADE;
DROP TABLE IF EXISTS "ORDER" CASCADE;
DROP TABLE IF EXISTS seat CASCADE;
DROP TABLE IF EXISTS hall CASCADE;
DROP TABLE IF EXISTS hall_type CASCADE;
DROP TABLE IF EXISTS movie CASCADE;
DROP TABLE IF EXISTS client CASCADE;

CREATE TABLE hall_type (
    hall_type_id SERIAL PRIMARY KEY,
    type_name    VARCHAR(50) NOT NULL UNIQUE,
    description  TEXT
);

CREATE TABLE hall (
    hallid       SERIAL PRIMARY KEY,
    hall_type_id INTEGER NOT NULL REFERENCES hall_type(hall_type_id),
    hallnumber   VARCHAR(50) NOT NULL UNIQUE,
    totalseats   INTEGER NOT NULL CHECK (totalseats > 0)
);

CREATE TABLE seat (
    seatid     SERIAL PRIMARY KEY,
    hallid     INTEGER NOT NULL REFERENCES hall(hallid),
    rownumber  INTEGER NOT NULL CHECK (rownumber > 0),
    seatnumber INTEGER NOT NULL CHECK (seatnumber > 0),
    seattype   VARCHAR(50) NOT NULL DEFAULT 'Standard',
    CONSTRAINT uq_seat_hall_row_num UNIQUE (hallid, rownumber, seatnumber)
);

CREATE TABLE client (
    clientid      SERIAL PRIMARY KEY,
    last_name     VARCHAR(50) NOT NULL,
    first_name    VARCHAR(50) NOT NULL,
    middle_name   VARCHAR(50),
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(20) NOT NULL,
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE movie (
    movieid     SERIAL PRIMARY KEY,
    title       VARCHAR(150) NOT NULL,
    genre       VARCHAR(100) NOT NULL,
    releaseyear INTEGER CHECK (releaseyear > 1900),
    baseprice   NUMERIC(8,2) NOT NULL CHECK (baseprice >= 0)
);

CREATE TABLE "ORDER" (
    orderid   SERIAL PRIMARY KEY,
    clientid  INTEGER NOT NULL REFERENCES client(clientid),
    orderdate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ticket (
    ticketid SERIAL PRIMARY KEY,
    orderid  INTEGER NOT NULL REFERENCES "ORDER"(orderid),
    movieid  INTEGER NOT NULL REFERENCES movie(movieid),
    seatid   INTEGER NOT NULL REFERENCES seat(seatid),
    showtime TIMESTAMP NOT NULL,
    CONSTRAINT uq_ticket_seat_showtime UNIQUE (seatid, showtime)
);

CREATE TABLE payment (
    paymentid     SERIAL PRIMARY KEY,
    orderid       INTEGER NOT NULL REFERENCES "ORDER"(orderid),
    amount        NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    paymentdate   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paymentmethod VARCHAR(50) NOT NULL
);