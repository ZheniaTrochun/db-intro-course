-- 1. кількість рядків (має збігатися з лабораторною 2)
SELECT 'zone'            AS table_name, COUNT(*) AS rows_count FROM zone
UNION ALL SELECT 'client',          COUNT(*) FROM client
UNION ALL SELECT 'game',            COUNT(*) FROM game
UNION ALL SELECT 'product',         COUNT(*) FROM product
UNION ALL SELECT 'computer',        COUNT(*) FROM computer
UNION ALL SELECT 'tariff',          COUNT(*) FROM tariff
UNION ALL SELECT 'gaming_session',  COUNT(*) FROM gaming_session
UNION ALL SELECT 'computer_game',   COUNT(*) FROM computer_game
UNION ALL SELECT 'session_product', COUNT(*) FROM session_product;

-- 2. клієнти: ПІБ збираємо назад з трьох частин
SELECT client_id,
       last_name || ' ' || first_name || ' ' || middle_name AS full_name,
       phone
FROM client
ORDER BY client_id;

-- 3. комп'ютери з конфігурацією (JOIN з zone відновлює стару таблицю computer)
SELECT pc.inventory_number, z.name AS zone, z.cpu, z.gpu, z.ram_gb, pc.status
FROM computer pc
JOIN zone z ON z.zone_id = pc.zone_id
ORDER BY pc.inventory_number;

-- 4. комп'ютери по зонах (запит A3 з лабораторної 4, тепер RAM береться з zone)
SELECT z.name AS zone, COUNT(*) AS computers_count, z.ram_gb
FROM zone z
JOIN computer pc ON pc.zone_id = z.zone_id
GROUP BY z.name, z.ram_gb
ORDER BY z.name;

-- 5. виручка по зонах (запит A5 з лабораторної 4, без змін)
SELECT z.name AS zone,
       COUNT(*) AS sessions_count,
       ROUND(SUM(EXTRACT(EPOCH FROM (s.ended_at - s.started_at)) / 3600
                 * s.hourly_price_at_start)::numeric, 2) AS revenue
FROM gaming_session s
JOIN computer pc ON pc.computer_id = s.computer_id
JOIN zone z ON z.zone_id = pc.zone_id
WHERE s.ended_at IS NOT NULL
GROUP BY z.name
ORDER BY revenue DESC;

-- 6. скільки клієнт витратив на товари (запит A6 з лабораторної 4, змінено через ПІБ)
SELECT c.last_name || ' ' || c.first_name AS client,
       SUM(sp.quantity * sp.price_at_sale) AS total_spent
FROM client c
JOIN gaming_session s ON s.client_id = c.client_id
JOIN session_product sp ON sp.session_id = s.session_id
GROUP BY c.client_id, c.last_name, c.first_name
ORDER BY total_spent DESC;

-- 7. вільні комп'ютери (запит з лабораторної 3, без змін)
SELECT pc.inventory_number, z.name AS zone
FROM computer pc
JOIN zone z ON z.zone_id = pc.zone_id
WHERE pc.status = 'working'
  AND NOT EXISTS (SELECT 1
                  FROM gaming_session s
                  WHERE s.computer_id = pc.computer_id
                    AND s.ended_at IS NULL)
ORDER BY pc.inventory_number;

-- 8. перевірка обмежень: кожен запит має дати помилку (запускати по одному)
-- зона з нульовою RAM:
-- INSERT INTO zone (name, cpu, gpu, ram_gb) VALUES ('Test', 'x', 'x', 0);
-- зона без процесора:
-- INSERT INTO zone (name, gpu, ram_gb) VALUES ('Test', 'x', 16);
-- клієнт без імені:
-- INSERT INTO client (last_name, phone, birth_date) VALUES ('Тестенко', '+380991234567', '2000-01-01');
-- комп'ютер у неіснуючій зоні:
-- INSERT INTO computer (zone_id, inventory_number) VALUES (99, 'PC-99');
-- комп'ютер із неправильним статусом:
-- UPDATE computer SET status = 'broken' WHERE computer_id = 1;
