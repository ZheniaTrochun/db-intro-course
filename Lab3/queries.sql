-- Lab 3 - VideoHub OLTP / DML
-- Перед запуском рекомендовано виконати Lab2/queries.sql для однакового початкового стану.

-- SELECT 1: публічні відео довші за 8 хвилин
SELECT video_id, title, duration_seconds
FROM videos
WHERE visibility = 'public' AND duration_seconds > 480
ORDER BY duration_seconds DESC;

-- SELECT 2: пошук користувачів за доменом email
SELECT user_id, username, email
FROM users
WHERE email LIKE '%@example.com'
ORDER BY username;

-- SELECT 3: відео, в назві яких є SQL
SELECT video_id, title, visibility
FROM videos
WHERE title ILIKE '%sql%'
ORDER BY title;

-- SELECT 4: коментарі до конкретного відео
SELECT comment_id, user_id, content
FROM comments
WHERE video_id = '10000000-0000-0000-0000-000000000005'
ORDER BY created_at;

-- SELECT 5: підписки на канал oleksandr
SELECT subscription_id, subscriber_id, channel_id
FROM subscriptions
WHERE channel_id = '00000000-0000-0000-0000-000000000001'
ORDER BY created_at;

-- Прибирання тестових записів, щоб скрипт можна було запускати повторно
DELETE FROM comments WHERE comment_id = '21000000-0000-0000-0000-000000000001';
DELETE FROM videos WHERE video_id = '11000000-0000-0000-0000-000000000001';
DELETE FROM users WHERE user_id = '01000000-0000-0000-0000-000000000001';

-- INSERT: стан до
SELECT * FROM users
WHERE user_id = '01000000-0000-0000-0000-000000000001';

INSERT INTO users (user_id, username, email, password_hash)
VALUES ('01000000-0000-0000-0000-000000000001','demo_user','demo.user@example.com','hash_demo');

-- INSERT: стан після
SELECT * FROM users
WHERE user_id = '01000000-0000-0000-0000-000000000001';

INSERT INTO videos (video_id,user_id,title,description,video_url,duration_seconds,visibility)
VALUES ('11000000-0000-0000-0000-000000000001',
        '01000000-0000-0000-0000-000000000001',
        'Draft SQL Video','Тестовий запис для OLTP',
        'https://videohub.local/v/demo-sql.mp4',240,'private');

-- UPDATE: до зміни
SELECT video_id, title, visibility
FROM videos
WHERE video_id = '11000000-0000-0000-0000-000000000001';

UPDATE videos
SET title = 'SQL Transactions Demo', visibility = 'unlisted'
WHERE video_id = '11000000-0000-0000-0000-000000000001';

-- UPDATE: після зміни
SELECT video_id, title, visibility
FROM videos
WHERE video_id = '11000000-0000-0000-0000-000000000001';

-- DELETE: створюємо коментар, перевіряємо, видаляємо та перевіряємо ще раз
INSERT INTO comments (comment_id,user_id,video_id,content)
VALUES ('21000000-0000-0000-0000-000000000001',
        '01000000-0000-0000-0000-000000000001',
        '11000000-0000-0000-0000-000000000001',
        'Тимчасовий коментар для перевірки DELETE');

SELECT * FROM comments
WHERE comment_id = '21000000-0000-0000-0000-000000000001';

DELETE FROM comments
WHERE comment_id = '21000000-0000-0000-0000-000000000001';

SELECT * FROM comments
WHERE comment_id = '21000000-0000-0000-0000-000000000001';
