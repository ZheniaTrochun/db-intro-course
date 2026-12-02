-- ЛР2, частина 1: Club, Client, Membership, Payment. Запускати першим.

DROP TABLE IF EXISTS Payment CASCADE;
DROP TABLE IF EXISTS Membership CASCADE;
DROP TABLE IF EXISTS Client CASCADE;
DROP TABLE IF EXISTS Club CASCADE;

CREATE TABLE Club (
    club_id SERIAL PRIMARY KEY,
    name    VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    phone   VARCHAR(20)  NOT NULL
);

CREATE TABLE Client (
    client_id         SERIAL PRIMARY KEY,
    first_name        VARCHAR(50)  NOT NULL,
    last_name         VARCHAR(50)  NOT NULL,
    phone             VARCHAR(20)  NOT NULL UNIQUE,
    email             VARCHAR(100) NOT NULL UNIQUE,
    birth_date        DATE,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);


CREATE TABLE Membership (
    membership_id SERIAL PRIMARY KEY,
    client_id     INTEGER NOT NULL REFERENCES Client(client_id),
    club_id       INTEGER NOT NULL REFERENCES Club(club_id),
    type          VARCHAR(20) NOT NULL CHECK (type IN ('monthly', 'quarterly', 'yearly')),
    price         NUMERIC(8,2) NOT NULL CHECK (price > 0),
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    CHECK (end_date > start_date)
);

CREATE TABLE Payment (
    payment_id    SERIAL PRIMARY KEY,
    membership_id INTEGER NOT NULL REFERENCES Membership(membership_id),
    amount        NUMERIC(8,2) NOT NULL CHECK (amount > 0),
    payment_date  DATE NOT NULL,
    method        VARCHAR(10) NOT NULL CHECK (method IN ('cash', 'card'))
);
