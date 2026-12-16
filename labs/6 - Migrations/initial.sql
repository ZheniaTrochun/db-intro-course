CREATE TABLE property_owner (
    owner_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    passport_data VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE street (
    street_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city VARCHAR(50) NOT NULL,
    street_name VARCHAR(80) NOT NULL,
    UNIQUE (city, street_name)
);

CREATE TABLE property (
    property_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id INT NOT NULL,
    street_id INT NOT NULL,
    building_number VARCHAR(10) NOT NULL,
    apartment_number VARCHAR(10) NOT NULL,
    FOREIGN KEY (owner_id) REFERENCES property_owner(owner_id),
    FOREIGN KEY (street_id) REFERENCES street(street_id),
    UNIQUE (street_id, building_number, apartment_number)
);

CREATE TABLE tenant (
    tenant_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE realtor (
    realtor_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    commission_rate DECIMAL(4, 2) NOT NULL
        CHECK (commission_rate >= 0)
);

CREATE TABLE application (
    application_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_id INT NOT NULL,
    property_id INT NOT NULL,
    submission_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('в обробці', 'схвалено', 'відхилено')),
    FOREIGN KEY (tenant_id) REFERENCES tenant(tenant_id),
    FOREIGN KEY (property_id) REFERENCES property(property_id)
);

CREATE TABLE lease_agreement (
    lease_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    realtor_id INT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL CHECK (end_date > start_date),
    rental_amount DECIMAL(12, 2) NOT NULL CHECK (rental_amount > 0),
    agency_commission DECIMAL(12, 2) CHECK (agency_commission >= 0),
    FOREIGN KEY (property_id) REFERENCES property(property_id),
    FOREIGN KEY (tenant_id) REFERENCES tenant(tenant_id),
    FOREIGN KEY (realtor_id) REFERENCES realtor(realtor_id),
    CONSTRAINT ch_ex_rieltor CHECK (
        (realtor_id IS NOT NULL AND agency_commission IS NOT NULL)
        OR
        (realtor_id IS NULL AND agency_commission IS NULL)
    )
);

-- Заповнення таблиці власників
INSERT INTO property_owner (full_name, phone_number, passport_data)
VALUES
    ('Іваненко Іван Іванович', '+380971234567', 'АМ123456'),
    ('Петренко Олена Василівна', '+380509876543', '001234567'),
    ('Коваленко Андрій Сергійович', '+380631112233', 'КБ987654');

-- Заповнення таблиці вулиць
INSERT INTO street (city, street_name)
VALUES
    ('Київ', 'Хрещатик'),
    ('Київ', 'Лесі Українки'),
    ('Львів', 'Городоцька'),
    ('Одеса', 'Дерибасівська');

-- Заповнення таблиці нерухомості
INSERT INTO property (
    owner_id,
    street_id,
    building_number,
    apartment_number
)
VALUES
    (1, 1, '10', '5'),
    (1, 2, '14', '80'),
    (2, 3, '25', '12'),
    (3, 4, '1', '3');

-- Заповнення таблиці орендарів
INSERT INTO tenant (full_name, phone_number)
VALUES
    ('Сидоренко Максим Петрович', '+380674445566'),
    ('Гончар Анна Ігорівна', '+380505556677'),
    ('Мельник Дмитро Олегович', '+380931239876');

-- Заповнення таблиці рієлторів
INSERT INTO realtor (full_name, phone_number, commission_rate)
VALUES
    ('Дмитренко Олег Олегович', '+380637778899', 5.00),
    ('Ковальчук Світлана Миколаївна', '+380978889900', 4.50),
    ('Павлюк Марина Сергіївна', '+380501112233', 4.00);

-- Заповнення таблиці заявок
INSERT INTO application (
    tenant_id,
    property_id,
    submission_date,
    status
)
VALUES
    (1, 1, '2026-09-01', 'схвалено'),
    (2, 2, '2026-09-03', 'схвалено'),
    (3, 3, '2026-09-05', 'в обробці'),
    (1, 4, '2026-09-07', 'схвалено');

-- Заповнення таблиці договорів
INSERT INTO lease_agreement (
    property_id,
    tenant_id,
    realtor_id,
    start_date,
    end_date,
    rental_amount,
    agency_commission
)
VALUES
    (1, 1, 1, '2026-10-01', '2027-09-30', 15000.00, 750.00),
    (2, 2, 2, '2026-10-05', '2027-04-05', 12000.00, 540.00),
    (4, 1, 3, '2026-11-01', '2027-10-31', 18000.00, 720.00);