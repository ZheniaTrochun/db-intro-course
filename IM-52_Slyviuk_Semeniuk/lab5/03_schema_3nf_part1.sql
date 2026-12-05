-- ЛР5: фінальна схема в 3НФ, частина 1 (Club, Client, Tariff, Membership, Payment).
-- Створює схему з нуля. Запускати першим.

DROP TABLE IF EXISTS Booking, GroupClass, Trainer, Payment, Membership, Tariff, Client, Club CASCADE;

CREATE TABLE Club (
    club_id SERIAL PRIMARY KEY,
    name    VARCHAR(100) NOT NULL,
    city    VARCHAR(50)  NOT NULL,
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

CREATE TABLE Tariff (
    tariff_id SERIAL PRIMARY KEY,
    club_id   INTEGER NOT NULL REFERENCES Club(club_id),
    type      VARCHAR(20) NOT NULL CHECK (type IN ('monthly', 'quarterly', 'yearly')),
    price     NUMERIC(8,2) NOT NULL CHECK (price > 0),
    UNIQUE (club_id, type)
);

CREATE TABLE Membership (
    membership_id SERIAL PRIMARY KEY,
    client_id     INTEGER NOT NULL REFERENCES Client(client_id),
    tariff_id     INTEGER NOT NULL REFERENCES Tariff(tariff_id),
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

INSERT INTO Club (name, city, address, phone) VALUES
    ('FitNet Центр',   'Київ', 'вул. Хрещатик 10',    '+380441112233'),
    ('FitNet Поділ',   'Київ', 'вул. Сагайдачного 5', '+380442223344'),
    ('FitNet Оболонь', 'Київ', 'пр. Оболонський 20',  '+380443334455');

INSERT INTO Client (first_name, last_name, phone, email, birth_date) VALUES
    ('Олена',  'Коваль',   '+380501112233', 'olena@gmail.com',  '2001-04-12'),
    ('Дмитро', 'Шевченко', '+380632223344', 'dmytro@gmail.com', '1998-09-30'),
    ('Ірина',  'Бондар',   '+380673334455', 'iryna@ukr.net',    '2004-01-05'),
    ('Максим', 'Ткаченко', '+380934445566', 'maks@gmail.com',   NULL);

INSERT INTO Tariff (club_id, type, price) VALUES
    (1, 'monthly',   800.00),
    (1, 'yearly',    7500.00),
    (2, 'quarterly', 2100.00),
    (3, 'monthly',   850.00);

INSERT INTO Membership (client_id, tariff_id, start_date, end_date) VALUES
    (1, 1, '2026-11-01', '2026-12-01'),
    (2, 2, '2026-01-15', '2027-01-15'),
    (3, 3, '2026-10-01', '2026-12-31'),
        (4, 4, '2026-12-01', '2026-12-31');

INSERT INTO Payment (membership_id, amount, payment_date, method) VALUES
    (1, 800.00,  '2026-11-01', 'card'),
    (2, 3750.00, '2026-01-15', 'card'),
    (2, 3750.00, '2026-07-15', 'card'),
    (3, 2100.00, '2026-10-01', 'cash'),
    (4, 850.00,  '2026-12-01', 'cash');

INSERT INTO Payment (membership_id, amount, payment_date, method) VALUES
    (1, 800.00,  '2026-11-01', 'card'),
    (2, 3750.00, '2026-01-15', 'card'),
    (2, 3750.00, '2026-07-15', 'card'),
    (3, 2100.00, '2026-10-01', 'cash'),
    (4, 850.00,  '2026-12-01', 'cash');

SELECT * FROM Club;
SELECT * FROM Tariff;
SELECT * FROM Membership;