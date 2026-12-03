-- 1. клієнт відмовився від батончиків: прибираємо покупку і повертаємо товар на склад (одна транзакція)
SELECT sp.session_id, p.name, sp.quantity
FROM session_product sp
JOIN product p ON p.product_id = sp.product_id
JOIN gaming_session s ON s.session_id = sp.session_id
JOIN client c ON c.client_id = s.client_id
WHERE c.phone = '+380501112233'
  AND s.ended_at IS NULL
  AND p.name = 'Шоколадний батончик';

BEGIN;

UPDATE product
SET stock_quantity = stock_quantity + 2
WHERE name = 'Шоколадний батончик';

DELETE FROM session_product
WHERE product_id = (SELECT product_id FROM product WHERE name = 'Шоколадний батончик')
  AND session_id IN (SELECT s.session_id
                     FROM gaming_session s
                     JOIN client c ON c.client_id = s.client_id
                     WHERE c.phone = '+380501112233' AND s.ended_at IS NULL);

COMMIT;

SELECT sp.session_id, p.name, sp.quantity
FROM session_product sp
JOIN product p ON p.product_id = sp.product_id
WHERE p.name = 'Шоколадний батончик';

SELECT name, stock_quantity
FROM product
WHERE name = 'Шоколадний батончик';

-- 2. прибираємо Counter-Strike 2 з PC-06
SELECT pc.inventory_number, g.title
FROM computer_game cg
JOIN computer pc ON pc.computer_id = cg.computer_id
JOIN game g ON g.game_id = cg.game_id
WHERE pc.inventory_number = 'PC-06'
ORDER BY g.title;

DELETE FROM computer_game
WHERE computer_id = (SELECT computer_id FROM computer WHERE inventory_number = 'PC-06')
  AND game_id = (SELECT game_id FROM game WHERE title = 'Counter-Strike 2');

SELECT pc.inventory_number, g.title
FROM computer_game cg
JOIN computer pc ON pc.computer_id = cg.computer_id
JOIN game g ON g.game_id = cg.game_id
WHERE pc.inventory_number = 'PC-06'
ORDER BY g.title;

-- 3. видаляємо гру Valorant (записи про її встановлення зникнуть самі, ON DELETE CASCADE)
SELECT g.title, pc.inventory_number
FROM computer_game cg
JOIN game g ON g.game_id = cg.game_id
JOIN computer pc ON pc.computer_id = cg.computer_id
WHERE g.title = 'Valorant';

DELETE FROM game
WHERE title = 'Valorant';

SELECT g.title, pc.inventory_number
FROM computer_game cg
JOIN game g ON g.game_id = cg.game_id
JOIN computer pc ON pc.computer_id = cg.computer_id
WHERE g.title = 'Valorant';

SELECT title
FROM game
WHERE title = 'Valorant';

-- 4. знімаємо з продажу товар, якого ще ніхто не купував
SELECT p.name
FROM product p
WHERE p.name = 'Чай холодний 0.5 л'
  AND NOT EXISTS (SELECT 1 FROM session_product sp WHERE sp.product_id = p.product_id);

DELETE FROM product
WHERE name = 'Чай холодний 0.5 л';

SELECT name
FROM product
WHERE name = 'Чай холодний 0.5 л';

-- 5. кількість рядків після всіх змін
SELECT 'zone'            AS table_name, COUNT(*) AS rows_count FROM zone
UNION ALL SELECT 'client',          COUNT(*) FROM client
UNION ALL SELECT 'game',            COUNT(*) FROM game
UNION ALL SELECT 'product',         COUNT(*) FROM product
UNION ALL SELECT 'computer',        COUNT(*) FROM computer
UNION ALL SELECT 'tariff',          COUNT(*) FROM tariff
UNION ALL SELECT 'gaming_session',  COUNT(*) FROM gaming_session
UNION ALL SELECT 'computer_game',   COUNT(*) FROM computer_game
UNION ALL SELECT 'session_product', COUNT(*) FROM session_product;


