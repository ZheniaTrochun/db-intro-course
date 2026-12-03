-- статистика по товарах: кількість, мінімальна, максимальна і середня ціна, залишок
SELECT COUNT(*)                  AS products_count,
       MIN(price)                AS min_price,
       MAX(price)                AS max_price,
       ROUND(AVG(price), 2)      AS avg_price,
       SUM(stock_quantity)       AS total_stock
FROM product;

-- A2. скільки сеансів усього, завершених і активних
SELECT COUNT(*)                  AS total_sessions,
       COUNT(ended_at)           AS finished_sessions,
       COUNT(*) - COUNT(ended_at) AS active_sessions
FROM gaming_session;

-- A3. GROUP BY: кількість комп'ютерів і середня RAM по зонах
SELECT z.name AS zone,
       COUNT(*) AS computers_count,
       ROUND(AVG(pc.ram_gb), 1) AS avg_ram_gb
FROM zone z
JOIN computer pc ON pc.zone_id = z.zone_id
GROUP BY z.name
ORDER BY z.name;

-- A4. HAVING: категорії товарів, де на складі разом більше 100 штук
SELECT category, SUM(stock_quantity) AS total_stock
FROM product
GROUP BY category
HAVING SUM(stock_quantity) > 100;

-- A5. кілька таблиць: виручка від завершених сеансів по зонах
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

-- A6. кілька таблиць: скільки кожен клієнт витратив на товари
SELECT c.full_name,
       SUM(sp.quantity * sp.price_at_sale) AS total_spent
FROM client c
JOIN gaming_session s ON s.client_id = c.client_id
JOIN session_product sp ON sp.session_id = s.session_id
GROUP BY c.full_name
ORDER BY total_spent DESC;
