-- Створення таблиці вулиць
CREATE TABLE street (
    street_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city VARCHAR(50) NOT NULL,
    street_name VARCHAR(80) NOT NULL,
    UNIQUE (city, street_name)
);

-- Заповнення таблиці
INSERT INTO street (city, street_name)
VALUES ('Київ', 'Хрещатик'),
       ('Київ', 'Лесі Українки'),
       ('Львів', 'Городоцька'),
       ('Одеса', 'Дерибасівська');

-- Додавання полів для адреси
ALTER TABLE property
ADD COLUMN street_id INT,
ADD COLUMN building_number VARCHAR(10),
ADD COLUMN apartment_number VARCHAR(10);