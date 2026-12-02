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