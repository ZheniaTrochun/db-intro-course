-- Лабораторна 2: перевірка. Запускати після 02_data.sql

-- 1. кількість рядків
SELECT 'zone'            AS table_name, COUNT(*) AS rows_count FROM zone
UNION ALL SELECT 'client',          COUNT(*) FROM client
UNION ALL SELECT 'game',            COUNT(*) FROM game
UNION ALL SELECT 'product',         COUNT(*) FROM product
UNION ALL SELECT 'computer',        COUNT(*) FROM computer
UNION ALL SELECT 'tariff',          COUNT(*) FROM tariff
UNION ALL SELECT 'gaming_session',  COUNT(*) FROM gaming_session
UNION ALL SELECT 'computer_game',   COUNT(*) FROM computer_game
UNION ALL SELECT 'session_product', COUNT(*) FROM session_product;

-- 2. усі сеанси
SELECT s.session_id,
       c.full_name,
       pc.inventory_number,
       z.name AS zone,
       t.name AS tariff,
       s.started_at,
       s.ended_at
FROM gaming_session s
JOIN client   c  ON c.client_id    = s.client_id
JOIN computer pc ON pc.computer_id = s.computer_id
JOIN zone     z  ON z.zone_id      = pc.zone_id
JOIN tariff   t  ON t.tariff_id    = s.tariff_id
ORDER BY s.session_id;

-- 3. вартість завершених сеансів
SELECT session_id,
       started_at,
       ended_at,
       hourly_price_at_start,
       ROUND((EXTRACT(EPOCH FROM (ended_at - started_at)) / 3600
              * hourly_price_at_start)::numeric, 2) AS session_cost
FROM gaming_session
WHERE ended_at IS NOT NULL
ORDER BY session_id;

-- 4. активні сеанси
SELECT s.session_id, c.full_name, pc.inventory_number, s.started_at
FROM gaming_session s
JOIN client   c  ON c.client_id    = s.client_id
JOIN computer pc ON pc.computer_id = s.computer_id
WHERE s.ended_at IS NULL;

-- 5. покупки в сеансах
SELECT sp.session_id, p.name, sp.quantity, sp.price_at_sale,
       sp.quantity * sp.price_at_sale AS line_total
FROM session_product sp
JOIN product p ON p.product_id = sp.product_id
ORDER BY sp.session_id, p.name;

-- 6. ігри по зонах
SELECT z.name AS zone, g.title, COUNT(*) AS computers_count
FROM computer_game cg
JOIN computer pc ON pc.computer_id = cg.computer_id
JOIN zone     z  ON z.zone_id      = pc.zone_id
JOIN game     g  ON g.game_id      = cg.game_id
GROUP BY z.name, g.title
ORDER BY z.name, g.title;

-- 7. тариф і комп'ютер з однієї зони (має бути 0 рядків)
SELECT s.session_id
FROM gaming_session s
JOIN computer pc ON pc.computer_id = s.computer_id
JOIN tariff   t  ON t.tariff_id    = s.tariff_id
WHERE pc.zone_id <> t.zone_id;

-- 8. сеанси на комп'ютерах на обслуговуванні (має бути 0 рядків)
SELECT s.session_id
FROM gaming_session s
JOIN computer pc ON pc.computer_id = s.computer_id
WHERE pc.status = 'maintenance';

-- 9. перевірка обмежень (кожен запит має дати помилку, запускати по одному)
-- дублікат телефону
-- INSERT INTO client (full_name, phone, birth_date) VALUES ('Тест', '+380501112233', '2000-01-01');
-- неправильний формат телефону
-- INSERT INTO client (full_name, phone, birth_date) VALUES ('Тест', '0501112233', '2000-01-01');
-- клієнт молодше 14
-- INSERT INTO client (full_name, phone, birth_date, registered_at) VALUES ('Тест', '+380991234567', '2020-01-01', '2026-12-01');
-- неіснуюча зона
-- INSERT INTO computer (zone_id, inventory_number, cpu, gpu, ram_gb) VALUES (99, 'PC-99', 'x', 'x', 16);
-- неправильний статус
-- UPDATE computer SET status = 'broken' WHERE computer_id = 1;
-- другий активний сеанс на PC-05
-- INSERT INTO gaming_session (client_id, computer_id, tariff_id, hourly_price_at_start) VALUES (3, 5, 4, 100.00);
-- кінець раніше початку
-- INSERT INTO gaming_session (client_id, computer_id, tariff_id, started_at, ended_at, hourly_price_at_start) VALUES (3, 4, 4, '2026-12-01 12:00', '2026-12-01 11:00', 100.00);
-- кількість товару 0
-- INSERT INTO session_product (session_id, product_id, quantity, price_at_sale) VALUES (3, 1, 0, 35.00);
