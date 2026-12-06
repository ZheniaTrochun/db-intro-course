-- 1. Виведення всіх користувачів
SELECT *
FROM users;


-- 2. Виведення окремих стовпців користувачів
SELECT user_id, nickname, email
FROM users;


-- 3. Виведення ігор з ціною більше 30
SELECT game_id, title, price
FROM games
WHERE price > 30;


-- 4. Виведення ігор жанру RPG
SELECT g.game_id, g.title
FROM games g
JOIN game_genre gg ON g.game_id = gg.game_id
JOIN genres gr ON gg.genre_id = gr.genre_id
WHERE gr.name = 'RPG';


-- 5. Виведення покупок користувача з ID = 1
SELECT purchase_id, game_id, price, purchase_date
FROM purchases
WHERE user_id = 1;


-- 6. Додавання нового користувача (INSERT)
INSERT INTO users (nickname, name, email, login, password_hash)
VALUES ('Lab3User', 'Lab3 Test', 'lab3_test@example.com', 'lab3_test', 'test_hash');


-- 7. Перевірка додавання користувача (SELECT)
SELECT user_id, nickname, name, email
FROM users
WHERE login = 'lab3_test';


-- 8. Зміна нікнейму користувача (UPDATE)
UPDATE users
SET nickname = 'UpdatedUser'
WHERE login = 'lab3_test';


-- 9. Перевірка зміни нікнейму користувача (SELECT)
SELECT user_id, nickname, login
FROM users
WHERE login = 'lab3_test';


-- 10. Видалення тестового користувача (DELETE)
DELETE FROM users
WHERE login = 'lab3_test';


-- 11. Перевірка видалення користувача (SELECT)
SELECT user_id, nickname, login
FROM users
WHERE login = 'lab3_test';