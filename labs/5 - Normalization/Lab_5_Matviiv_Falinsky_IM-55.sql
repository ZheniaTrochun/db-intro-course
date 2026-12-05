-- ============================================================================
-- Лабораторна робота №5: Нормалізація бази даних (3НФ)
-- Виконали: Матвіїв Ростислав, Фалінський Костянтин (група ІМ-55)
-- ============================================================================

-- Очищення таблиць перед повторним запуском (у зворотному порядку залежностей)
DROP TABLE IF EXISTS Match_Player CASCADE;
DROP TABLE IF EXISTS Player_Inventory CASCADE;
DROP TABLE IF EXISTS Item_Characteristic CASCADE;
DROP TABLE IF EXISTS Match CASCADE;
DROP TABLE IF EXISTS Player CASCADE;
DROP TABLE IF EXISTS Item CASCADE;
DROP TABLE IF EXISTS Characteristic CASCADE;
DROP TABLE IF EXISTS Item_Class CASCADE;
DROP TABLE IF EXISTS Server CASCADE;

-- ============================================================================
-- 1. СТВОРЕННЯ ТАБЛИЦЬ У 3НФ (DDL)
-- ============================================================================

-- 1.1. Таблиця ігрових серверів (3НФ, без змін)
CREATE TABLE Server (
    server_id    SERIAL PRIMARY KEY,
    name         VARCHAR(255) NOT NULL UNIQUE,
    region       VARCHAR(50)  NOT NULL,
    max_capacity INTEGER      NOT NULL CHECK (max_capacity > 0)
);

-- 1.2. Таблиця гравців (3НФ, без змін)
CREATE TABLE Player (
    player_id  SERIAL PRIMARY KEY,
    server_id  INTEGER      NOT NULL,
    nickname   VARCHAR(32)  NOT NULL UNIQUE,
    email      VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    level      INTEGER      NOT NULL DEFAULT 1 CHECK (level > 0),
    rating     INTEGER      NOT NULL DEFAULT 1000 CHECK (rating >= 0),
    CONSTRAINT fk_player_server
        FOREIGN KEY (server_id) REFERENCES Server(server_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.3. Довідник класів предметів (нова таблиця — усуває транзитивну залежність class_name -> category)
CREATE TABLE Item_Class (
    class_id   SERIAL PRIMARY KEY,
    class_name VARCHAR(100) NOT NULL UNIQUE,
    category   VARCHAR(50)  NOT NULL CHECK (category IN ('Character', 'Ship', 'Resource'))
);

-- 1.4. Каталог внутрішньоігрових предметів (нормалізовано до 3НФ)
CREATE TABLE Item (
    item_id  SERIAL PRIMARY KEY,
    name     VARCHAR(255) NOT NULL UNIQUE,
    class_id INTEGER      NOT NULL,
    CONSTRAINT fk_item_class
        FOREIGN KEY (class_id) REFERENCES Item_Class(class_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.5. Довідник характеристик предметів (нова таблиця — усуває часткову залежність characteristic -> unit)
CREATE TABLE Characteristic (
    characteristic_id SERIAL PRIMARY KEY,
    name              VARCHAR(100) NOT NULL UNIQUE,
    unit              VARCHAR(30)
);

-- 1.6. Значення характеристик для конкретних предметів (нова асоціативна таблиця M:N — забезпечує 1НФ та 2НФ)
CREATE TABLE Item_Characteristic (
    item_id           INTEGER      NOT NULL,
    characteristic_id INTEGER      NOT NULL,
    char_value        VARCHAR(255) NOT NULL,
    CONSTRAINT pk_item_characteristic
        PRIMARY KEY (item_id, characteristic_id),
    CONSTRAINT fk_ic_item
        FOREIGN KEY (item_id) REFERENCES Item(item_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ic_characteristic
        FOREIGN KEY (characteristic_id) REFERENCES Characteristic(characteristic_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.7. Інвентар гравців (3НФ, без змін)
CREATE TABLE Player_Inventory (
    player_id     INTEGER NOT NULL,
    item_id       INTEGER NOT NULL,
    quantity      INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
    item_level    INTEGER CHECK (item_level IS NULL OR item_level >= 0),
    acquired_date DATE    NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_player_inventory
        PRIMARY KEY (player_id, item_id),
    CONSTRAINT fk_inventory_player
        FOREIGN KEY (player_id) REFERENCES Player(player_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_inventory_item
        FOREIGN KEY (item_id) REFERENCES Item(item_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.8. Таблиця проведених матчів (3НФ, без змін)
CREATE TABLE Match (
    match_id   SERIAL PRIMARY KEY,
    server_id  INTEGER   NOT NULL,
    match_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    duration   INTEGER   NOT NULL CHECK (duration > 0),
    CONSTRAINT fk_match_server
        FOREIGN KEY (server_id) REFERENCES Server(server_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.9. Статистика участі гравців у матчах (3НФ, без змін)
CREATE TABLE Match_Player (
    match_id         INTEGER     NOT NULL,
    player_id        INTEGER     NOT NULL,
    result           VARCHAR(20) NOT NULL CHECK (result IN ('Victory', 'Defeat', 'Draw')),
    score            INTEGER     NOT NULL DEFAULT 0 CHECK (score >= 0),
    resources_earned INTEGER     NOT NULL DEFAULT 0 CHECK (resources_earned >= 0),
    kills            INTEGER     NOT NULL DEFAULT 0 CHECK (kills >= 0),
    deaths           INTEGER     NOT NULL DEFAULT 0 CHECK (deaths >= 0),
    CONSTRAINT pk_match_player
        PRIMARY KEY (match_id, player_id),
    CONSTRAINT fk_mp_match
        FOREIGN KEY (match_id) REFERENCES Match(match_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_mp_player
        FOREIGN KEY (player_id) REFERENCES Player(player_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================================
-- 2. ЗАПОВНЕННЯ ТЕСТОВИМИ ДАНИМИ (DML: INSERT INTO)
-- ============================================================================

-- 2.1. Сервери (5 рядків)
INSERT INTO Server (server_id, name, region, max_capacity) VALUES
    (1, 'EU-Central-1', 'Europe',        15000),
    (2, 'EU-West-2',    'Europe',        12000),
    (3, 'NA-East-1',    'North America', 10000),
    (4, 'ASIA-Tokyo-1', 'Asia',          20000),
    (5, 'UA-Kyiv-Test', 'Europe',         5000);

-- 2.2. Гравці (5 рядків)
INSERT INTO Player (player_id, server_id, nickname, email, created_at, level, rating) VALUES
    (1, 1, 'Rostislav77', 'rostyslav@example.com', '2026-09-01 14:20:00', 25, 1850),
    (2, 1, 'DianaStar',   'diana@example.com',     '2026-09-02 18:10:00', 22, 1720),
    (3, 2, 'AlexVanguard','alex.v@example.com',    '2026-09-10 11:05:00', 15, 1410),
    (4, 3, 'NightHunter', 'hunter@example.com',    '2026-09-15 21:45:00', 30, 2100),
    (5, 1, 'CyberPartner','partner@example.com',   '2026-09-20 09:30:00', 18, 1560);

-- 2.3. Класи предметів (5 рядків)
INSERT INTO Item_Class (class_id, class_name, category) VALUES
    (1, 'Heavy Cruiser',           'Ship'),
    (2, 'Battleship',              'Ship'),
    (3, 'Super Cruiser',           'Ship'),
    (4, 'Special Fleet Commander', 'Character'),
    (5, 'Crafting Currency',       'Resource');

-- 2.4. Предмети в каталозі (5 рядків)
INSERT INTO Item (item_id, name, class_id) VALUES
    (1, 'Napoli',      1),
    (2, 'Schlieffen',  2),
    (3, 'Conde',       3),
    (4, 'Commander_X', 4),
    (5, 'Steel_Ingot', 5);

-- 2.5. Довідник характеристик (7 рядків)
INSERT INTO Characteristic (characteristic_id, name, unit) VALUES
    (1, 'Caliber',                 'mm'),
    (2, 'Speed',                   'knots'),
    (3, 'Secondary Battery Range', 'km'),
    (4, 'Special Ability',         NULL),
    (5, 'Reload Speed Bonus',      '%'),
    (6, 'Survivability Bonus',     '%'),
    (7, 'Usage',                   NULL);

-- 2.6. Значення характеристик предметів (12 рядків — усі факти з ЛР №2 збережено без втрат)
INSERT INTO Item_Characteristic (item_id, characteristic_id, char_value) VALUES
    -- Napoli
    (1, 1, '254'),
    (1, 2, '35.5'),
    (1, 4, 'Exhaust Smoke Generator'),
    -- Schlieffen
    (2, 1, '420'),
    (2, 3, '12.5'),
    (2, 4, 'Torpedoes'),
    -- Conde
    (3, 1, '240'),
    (3, 2, '35'),
    (3, 4, 'Burst Fire Mode'),
    -- Commander_X
    (4, 5, '+10'),
    (4, 6, '+5'),
    -- Steel_Ingot
    (5, 7, 'Rare crafting and upgrade currency earned in ranked matches');

-- 2.7. Інвентар гравців (6 рядків)
INSERT INTO Player_Inventory (player_id, item_id, quantity, item_level, acquired_date) VALUES
    (1, 1,   1,   10, '2026-09-05'),
    (1, 5, 450, NULL, '2026-09-06'),
    (2, 3,   1,   10, '2026-09-08'),
    (2, 4,   1,   21, '2026-09-09'),
    (3, 2,   1,   10, '2026-09-12'),
    (4, 5, 800, NULL, '2026-09-18');

-- 2.8. Матчі (5 рядків)
INSERT INTO Match (match_id, server_id, match_date, duration) VALUES
    (1, 1, '2026-10-01 19:00:00',  920),
    (2, 1, '2026-10-01 19:30:00', 1050),
    (3, 2, '2026-10-02 20:15:00',  840),
    (4, 1, '2026-10-03 21:00:00', 1180),
    (5, 3, '2026-10-04 22:10:00',  760);

-- 2.9. Результати участі гравців у матчах (6 рядків)
INSERT INTO Match_Player (match_id, player_id, result, score, resources_earned, kills, deaths) VALUES
    (1, 1, 'Victory', 2450, 120, 4, 0),
    (1, 2, 'Victory', 2180, 110, 3, 0),
    (1, 3, 'Defeat',  1340,  50, 1, 1),
    (2, 1, 'Victory', 2690, 150, 5, 0),
    (3, 4, 'Victory', 2810, 160, 4, 0),
    (4, 5, 'Draw',    1600,  80, 2, 1);

-- Оновлення лічильників SERIAL після явної вставки ID
SELECT setval('server_server_id_seq',                 (SELECT MAX(server_id)         FROM Server));
SELECT setval('player_player_id_seq',                 (SELECT MAX(player_id)         FROM Player));
SELECT setval('item_class_class_id_seq',              (SELECT MAX(class_id)          FROM Item_Class));
SELECT setval('item_item_id_seq',                     (SELECT MAX(item_id)           FROM Item));
SELECT setval('characteristic_characteristic_id_seq', (SELECT MAX(characteristic_id) FROM Characteristic));
SELECT setval('match_match_id_seq',                   (SELECT MAX(match_id)          FROM Match));

-- ============================================================================
-- 3. ПЕРЕВІРКА НОРМАЛІЗОВАНОЇ СХЕМИ (SELECT)
-- ============================================================================

-- 3.1. Повний каталог предметів із класами, категоріями та атомарними характеристиками
SELECT i.name        AS item_name,
       cls.class_name,
       cls.category,
       c.name        AS characteristic,
       ic.char_value AS value,
       c.unit
FROM Item i
INNER JOIN Item_Class cls         ON i.class_id = cls.class_id
INNER JOIN Item_Characteristic ic ON i.item_id = ic.item_id
INNER JOIN Characteristic c       ON ic.characteristic_id = c.characteristic_id
ORDER BY i.item_id, c.characteristic_id;

-- 3.2. Новий запит, неможливий до 1НФ: фільтрація кораблів за конкретною характеристикою (Caliber)
SELECT i.name        AS ship_name,
       cls.class_name,
       ic.char_value AS caliber,
       c.unit
FROM Item i
INNER JOIN Item_Class cls         ON i.class_id = cls.class_id
INNER JOIN Item_Characteristic ic ON i.item_id = ic.item_id
INNER JOIN Characteristic c       ON ic.characteristic_id = c.characteristic_id
WHERE cls.category = 'Ship'
  AND c.name = 'Caliber'
ORDER BY i.name;

-- 3.3. Перевірка сумісності зі старим запитом інвентарю (аналог запиту 2.2 з ЛР №4)
SELECT p.nickname,
       i.name AS item_name,
       cls.category,
       pi.quantity,
       pi.item_level
FROM Player p
LEFT JOIN Player_Inventory pi ON p.player_id = pi.player_id
LEFT JOIN Item i              ON pi.item_id  = i.item_id
LEFT JOIN Item_Class cls      ON i.class_id  = cls.class_id
ORDER BY p.nickname, i.name;