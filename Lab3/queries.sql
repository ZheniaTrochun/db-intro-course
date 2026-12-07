SELECT video_id, title, duration_seconds
FROM videos
WHERE visibility = 'public' AND duration_seconds > 480
ORDER BY duration_seconds DESC;

SELECT user_id, username, email
FROM users
WHERE email LIKE '%@example.com'
ORDER BY username;

SELECT video_id, title, visibility
FROM videos
WHERE title ILIKE '%sql%'
ORDER BY title;

SELECT comment_id, user_id, content
FROM comments
WHERE video_id = '10000000-0000-0000-0000-000000000005'
ORDER BY created_at;

SELECT subscription_id, subscriber_id, channel_id
FROM subscriptions
WHERE channel_id = '00000000-0000-0000-0000-000000000001'
ORDER BY created_at;

DELETE FROM comments WHERE comment_id = '21000000-0000-0000-0000-000000000001';
DELETE FROM videos WHERE video_id = '11000000-0000-0000-0000-000000000001';
DELETE FROM users WHERE user_id = '01000000-0000-0000-0000-000000000001';

SELECT * FROM users
WHERE user_id = '01000000-0000-0000-0000-000000000001';

INSERT INTO users (user_id, username, email, password_hash)
VALUES ('01000000-0000-0000-0000-000000000001','demo_user','demo.user@example.com','hash_demo');

SELECT * FROM users
WHERE user_id = '01000000-0000-0000-0000-000000000001';

INSERT INTO videos (video_id,user_id,title,description,video_url,duration_seconds,visibility)
VALUES ('11000000-0000-0000-0000-000000000001',
        '01000000-0000-0000-0000-000000000001',
        'Draft SQL Video','Тестовий запис для OLTP',
        'https://videohub.local/v/demo-sql.mp4',240,'private');

SELECT video_id, title, visibility
FROM videos
WHERE video_id = '11000000-0000-0000-0000-000000000001';

UPDATE videos
SET title = 'SQL Transactions Demo', visibility = 'unlisted'
WHERE video_id = '11000000-0000-0000-0000-000000000001';

SELECT video_id, title, visibility
FROM videos
WHERE video_id = '11000000-0000-0000-0000-000000000001';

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
