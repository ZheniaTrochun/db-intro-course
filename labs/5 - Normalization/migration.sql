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