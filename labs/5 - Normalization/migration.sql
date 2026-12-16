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

-- Перенесення адресних даних
UPDATE property
SET street_id = 1, building_number = '10', apartment_number = '5'
WHERE property_id = 1;

UPDATE property
SET street_id = 2, building_number = '14', apartment_number = '80'
WHERE property_id = 2;

UPDATE property
SET street_id = 3, building_number = '25', apartment_number = '12'
WHERE property_id = 3;

UPDATE property
SET street_id = 4, building_number = '1', apartment_number = '3'
WHERE property_id = 4;

-- Обов'язкові поля
ALTER TABLE property
ALTER COLUMN street_id SET NOT NULL,
ALTER COLUMN building_number SET NOT NULL,
ALTER COLUMN apartment_number SET NOT NULL;

-- Зовнішній ключ
ALTER TABLE property
ADD FOREIGN KEY (street_id) REFERENCES street(street_id);

-- Унікальність адреси
ALTER TABLE property
ADD UNIQUE (street_id, building_number, apartment_number);

-- Видалення старого поля
ALTER TABLE property
DROP COLUMN adress;