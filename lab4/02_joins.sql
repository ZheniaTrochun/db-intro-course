-- J1. INNER JOIN: хто що купив
SELECT c.full_name, p.name AS product, sp.quantity,
       sp.quantity * sp.price_at_sale AS line_total
FROM client c
INNER JOIN gaming_session s ON s.client_id = c.client_id
INNER JOIN session_product sp ON sp.session_id = s.session_id
INNER JOIN product p ON p.product_id = sp.product_id
ORDER BY c.full_name, p.name;

-- J2. LEFT JOIN: усі тарифи і кількість сеансів (навіть якщо сеансів 0)
SELECT z.name AS zone, t.name AS tariff, COUNT(s.session_id) AS sessions_count
FROM tariff t
JOIN zone z ON z.zone_id = t.zone_id
LEFT JOIN gaming_session s ON s.tariff_id = t.tariff_id
GROUP BY z.name, t.name
ORDER BY z.name, t.name;

-- J3. RIGHT JOIN: усі комп'ютери і кількість сеансів (навіть якщо сеансів 0)
SELECT pc.inventory_number, pc.status, COUNT(s.session_id) AS sessions_count
FROM gaming_session s
RIGHT JOIN computer pc ON pc.computer_id = s.computer_id
GROUP BY pc.inventory_number, pc.status
ORDER BY pc.inventory_number;

-- J4. FULL JOIN: порівнюємо ігри в зонах Standard і VIP
SELECT COALESCE(a.title, b.title) AS game,
       a.title AS in_standard,
       b.title AS in_vip
FROM (SELECT DISTINCT g.game_id, g.title
      FROM computer_game cg
      JOIN computer pc ON pc.computer_id = cg.computer_id
      JOIN zone z ON z.zone_id = pc.zone_id
      JOIN game g ON g.game_id = cg.game_id
      WHERE z.name = 'Standard') a
FULL JOIN (SELECT DISTINCT g.game_id, g.title
           FROM computer_game cg
           JOIN computer pc ON pc.computer_id = cg.computer_id
           JOIN zone z ON z.zone_id = pc.zone_id
           JOIN game g ON g.game_id = cg.game_id
           WHERE z.name = 'VIP') b
  ON b.game_id = a.game_id
ORDER BY game;

-- J5. CROSS JOIN: прайс-лист, ціна кожного тарифу за 1, 3 і 5 годин
SELECT z.name AS zone, t.name AS tariff, h.hours,
       t.price_per_hour * h.hours AS price
FROM tariff t
JOIN zone z ON z.zone_id = t.zone_id
CROSS JOIN (SELECT 1 AS hours UNION ALL SELECT 3 UNION ALL SELECT 5) h
ORDER BY z.name, t.name, h.hours;
