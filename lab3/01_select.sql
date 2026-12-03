
-- 1. усі клієнти
SELECT client_id, full_name, phone
FROM client
ORDER BY client_id;

-- 2. комп'ютери зони VIP
SELECT pc.inventory_number, pc.cpu, pc.gpu, pc.ram_gb
FROM computer pc
JOIN zone z ON z.zone_id = pc.zone_id
WHERE z.name = 'VIP'
ORDER BY pc.inventory_number;

-- 3. вільні комп'ютери (працюють і немає активного сеансу)
SELECT pc.inventory_number, z.name AS zone
FROM computer pc
JOIN zone z ON z.zone_id = pc.zone_id
WHERE pc.status = 'working'
  AND NOT EXISTS (SELECT 1
                  FROM gaming_session s
                  WHERE s.computer_id = pc.computer_id
                    AND s.ended_at IS NULL)
ORDER BY pc.inventory_number;

-- 4. тарифи дорожче 60 грн за годину
SELECT z.name AS zone, t.name AS tariff, t.price_per_hour
FROM tariff t
JOIN zone z ON z.zone_id = t.zone_id
WHERE t.price_per_hour > 60
ORDER BY t.price_per_hour DESC;

-- 5. клієнт за телефоном
SELECT client_id, full_name, email, birth_date
FROM client
WHERE phone = '+380501112233';

-- 6. активні сеанси
SELECT s.session_id, c.full_name, pc.inventory_number, s.started_at
FROM gaming_session s
JOIN client c ON c.client_id = s.client_id
JOIN computer pc ON pc.computer_id = s.computer_id
WHERE s.ended_at IS NULL
ORDER BY s.started_at;

-- 7. усі сеанси одного клієнта (за телефоном)
SELECT s.session_id, pc.inventory_number, t.name AS tariff, s.started_at, s.ended_at
FROM gaming_session s
JOIN client c ON c.client_id = s.client_id
JOIN computer pc ON pc.computer_id = s.computer_id
JOIN tariff t ON t.tariff_id = s.tariff_id
WHERE c.phone = '+380501112233'
ORDER BY s.started_at;

-- 8. товари, яких на складі менше 30
SELECT name, category, stock_quantity
FROM product
WHERE stock_quantity < 30
ORDER BY stock_quantity;

-- 9. ігри з віковим обмеженням до 12 років
SELECT title, genre, age_rating
FROM game
WHERE age_rating <= 12
ORDER BY title;

-- 10. що купили в першому сеансі
SELECT p.name, sp.quantity, sp.price_at_sale
FROM session_product sp
JOIN product p ON p.product_id = sp.product_id
WHERE sp.session_id = 1
ORDER BY p.name;
