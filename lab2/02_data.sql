-- Лабораторна 2: тестові дані. Запускати після 01_schema.sql

-- zone
INSERT INTO zone (name, description) VALUES
    ('Standard', 'Звичайні комп''ютери для щоденної гри'),
    ('VIP',      'Потужні комп''ютери та зручні крісла'),
    ('Bootcamp', 'Окрема кімната для команд');

-- client
INSERT INTO client (full_name, phone, email, birth_date, registered_at) VALUES
    ('Коваленко Андрій Петрович',   '+380501112233', 'kovalenko@example.com', '2004-03-15', '2025-09-01'),
    ('Мельник Олена Сергіївна',     '+380672223344', 'melnyk@example.com',    '2003-07-22', '2025-09-10'),
    ('Шевченко Максим Ігорович',    '+380933334455', NULL,                    '2008-11-05', '2026-01-20'),
    ('Бондаренко Ірина Василівна',  '+380504445566', 'bondarenko@example.com','2001-01-30', '2026-02-14'),
    ('Ткаченко Денис Олегович',     '+380665556677', 'tkachenko@example.com', '2006-05-18', '2026-03-03');

-- game
INSERT INTO game (title, genre, age_rating) VALUES
    ('Counter-Strike 2', 'Шутер',    16),
    ('Dota 2',           'MOBA',     12),
    ('EA Sports FC 25',  'Спорт',     0),
    ('Minecraft',        'Пісочниця', 0),
    ('Cyberpunk 2077',   'RPG',      18);

-- product
INSERT INTO product (name, category, price, stock_quantity) VALUES
    ('Кола 0.5 л',            'Напої', 35.00, 40),
    ('Енергетик 0.5 л',       'Напої', 55.00, 25),
    ('Чіпси',                 'Снеки', 45.00, 30),
    ('Шоколадний батончик',   'Снеки', 30.00, 50),
    ('Вода негазована 0.5 л', 'Напої', 20.00, 60);

-- computer (PC-03 на обслуговуванні)
INSERT INTO computer (zone_id, inventory_number, cpu, gpu, ram_gb, status) VALUES
    (1, 'PC-01', 'Intel Core i5-12400F', 'GeForce RTX 3050',    16, 'working'),
    (1, 'PC-02', 'Intel Core i5-12400F', 'GeForce RTX 3050',    16, 'working'),
    (1, 'PC-03', 'Intel Core i5-12400F', 'GeForce RTX 3050',    16, 'maintenance'),
    (2, 'PC-04', 'Intel Core i7-13700K', 'GeForce RTX 4070',    32, 'working'),
    (2, 'PC-05', 'Intel Core i7-13700K', 'GeForce RTX 4070',    32, 'working'),
    (3, 'PC-06', 'AMD Ryzen 7 5800X',    'GeForce RTX 4060 Ti', 32, 'working');

-- tariff
INSERT INTO tariff (zone_id, name, price_per_hour, is_active) VALUES
    (1, 'Стандарт',     60.00, TRUE),
    (1, 'Нічний',       40.00, TRUE),
    (1, 'Студентський', 50.00, TRUE),
    (2, 'VIP',         100.00, TRUE),
    (2, 'VIP нічний',   70.00, TRUE),
    (3, 'Команда',      80.00, TRUE);

-- computer_game
INSERT INTO computer_game (computer_id, game_id, installed_at, version) VALUES
    (1, 1, '2026-09-01', '1.0.5'),
    (1, 2, '2026-09-01', '7.37'),
    (2, 1, '2026-09-01', '1.0.5'),
    (2, 4, '2026-09-05', '1.21'),
    (4, 1, '2026-09-01', '1.0.5'),
    (4, 3, '2026-09-10', '1.2'),
    (4, 5, '2026-10-01', '2.1'),
    (5, 5, '2026-10-01', '2.1'),
    (6, 2, '2026-09-01', '7.37');

-- gaming_session (останні два ще тривають)
INSERT INTO gaming_session (client_id, computer_id, tariff_id, started_at, ended_at, hourly_price_at_start) VALUES
    (1, 1, 1, '2026-11-28 14:00:00', '2026-11-28 17:00:00',  60.00),
    (2, 2, 3, '2026-11-28 15:30:00', '2026-11-28 17:30:00',  50.00),
    (3, 4, 4, '2026-11-29 18:00:00', '2026-11-29 21:00:00', 100.00),
    (4, 1, 2, '2026-11-29 23:30:00', '2026-11-30 03:30:00',  40.00),
    (5, 6, 6, '2026-11-30 19:00:00', '2026-11-30 22:00:00',  80.00),
    (1, 5, 4, '2026-12-01 20:00:00', NULL,                  100.00),
    (2, 2, 1, '2026-12-01 20:30:00', NULL,                   60.00);

-- session_product
INSERT INTO session_product (session_id, product_id, quantity, price_at_sale) VALUES
    (1, 1, 2, 35.00),
    (1, 3, 1, 45.00),
    (2, 1, 1, 35.00),
    (3, 2, 1, 55.00),
    (5, 5, 3, 20.00),
    (6, 4, 2, 30.00);
