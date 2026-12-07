-- 1. Перегляд назв і цін усіх ігор
SELECT game_id, title, price
FROM games;

-- 2. Вибір ігор дорожчих за 20
SELECT game_id, title, price
FROM games
WHERE price > 20;

-- 3. Перегляд ігор у бібліотеках користувачів
SELECT u.nickname, g.title, lg.added_at
FROM library_games lg
JOIN libraries l ON lg.library_id = l.library_id
JOIN users u ON l.user_id = u.user_id
JOIN games g ON lg.game_id = g.game_id;

-- 4. Додавання тестового жанру
INSERT INTO genres (name, description)
VALUES ('Test Genre', 'Тестовий жанр для перевірки INSERT');

-- 5. Перевірка доданого жанру
SELECT genre_id, name, description
FROM genres
WHERE name = 'Test Genre';

-- 6. Оновлення опису тестового жанру
UPDATE genres
SET description = 'Опис оновлено під час перевірки UPDATE'
WHERE name = 'Test Genre';

-- 7. Перевірка оновленого жанру
SELECT genre_id, name, description
FROM genres
WHERE name = 'Test Genre';

-- 8. Перевірка рядка перед видаленням
SELECT genre_id, name, description
FROM genres
WHERE name = 'Test Genre';

-- 9. Видалення тестового жанру
DELETE FROM genres
WHERE name = 'Test Genre';

-- 10. Перевірка видалення тестового жанру
SELECT genre_id, name, description
FROM genres
WHERE name = 'Test Genre';
