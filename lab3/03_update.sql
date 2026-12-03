-- 1. змінюємо email клієнта (перед зміною перевіряємо той самий WHERE)
SELECT client_id, full_name, email
FROM client
WHERE phone = '+380501112233';

UPDATE client
SET email = 'kovalenko.new@example.com'
WHERE phone = '+380501112233';

SELECT client_id, full_name, email
FROM client
WHERE phone = '+380501112233';

-- 2. змінюємо ціну тарифу «Стандарт» у зоні Standard
SELECT t.name, t.price_per_hour
FROM tariff t
JOIN zone z ON z.zone_id = t.zone_id
WHERE z.name = 'Standard' AND t.name = 'Стандарт';

UPDATE tariff
SET price_per_hour = 65.00
WHERE name = 'Стандарт'
  AND zone_id = (SELECT zone_id FROM zone WHERE name = 'Standard');

SELECT t.name, t.price_per_hour
FROM tariff t
JOIN zone z ON z.zone_id = t.zone_id
WHERE z.name = 'Standard' AND t.name = 'Стандарт';

-- старі сеанси зберігають стару ціну
SELECT s.session_id, s.hourly_price_at_start
FROM gaming_session s
JOIN tariff t ON t.tariff_id = s.tariff_id
WHERE t.name = 'Стандарт'
ORDER BY s.session_id;

-- 3. комп'ютер PC-06 на обслуговування
SELECT inventory_number, status
FROM computer
WHERE inventory_number = 'PC-06';

UPDATE computer
SET status = 'maintenance'
WHERE inventory_number = 'PC-06';

SELECT inventory_number, status
FROM computer
WHERE inventory_number = 'PC-06';

-- 4. завершуємо сеанс клієнтки Лисенко і списуємо колу зі складу (одна транзакція)
BEGIN;

UPDATE gaming_session
SET ended_at = TIMESTAMP '2026-12-03 17:00:00'
WHERE ended_at IS NULL
  AND client_id = (SELECT client_id FROM client WHERE phone = '+380637778899');

UPDATE product
SET stock_quantity = stock_quantity - 2
WHERE name = 'Кола 0.5 л';

COMMIT;

SELECT s.session_id, s.started_at, s.ended_at,
       ROUND((EXTRACT(EPOCH FROM (s.ended_at - s.started_at)) / 3600
              * s.hourly_price_at_start)::numeric, 2) AS session_cost
FROM gaming_session s
JOIN client c ON c.client_id = s.client_id
WHERE c.phone = '+380637778899';

SELECT name, stock_quantity
FROM product
WHERE name = 'Кола 0.5 л';

-- 5. підвищуємо ціни на снеки на 10%
SELECT name, price
FROM product
WHERE category = 'Снеки'
ORDER BY name;

UPDATE product
SET price = ROUND(price * 1.10, 2)
WHERE category = 'Снеки';

SELECT name, price
FROM product
WHERE category = 'Снеки'
ORDER BY name;
