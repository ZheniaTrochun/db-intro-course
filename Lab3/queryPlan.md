## SELECT запити:

Книги, які написані раніше 2025 року
```sql
SELECT isbm, publication_date, pages, language
FROM book_metadata
WHERE publication_date < '2025-01-01 00:00:00';
```

Користувачі без аватарки
```sql
SELECT id, name, surname
FROM user_profile
WHERE avatar_image_url IS NULL;
```

Відгуки, де текст довше 25 символів
```sql
SELECT user_id, book_isbn, text, rating, type, status
FROM rate
WHERE CHAR_LENGTH(text) > 25;
```


## INSERT запити:

Користувач 
```sql
INSERT INTO users (nickname, email, pass_hash)
VALUES ('mykhailo_kots', 'mykhailo@library.ua', '$2b$12$hashNewUser01');
RETURNING *;
```

Книга
```sql
INSERT INTO book (isbn, title, status, subscription_level)
VALUES ('978-966-01-0006-6', 'Intermezzo', 'published', 'guest');
RETURNING *;
```

Авторство книги за створеним користувачем
```sql
INSERT INTO book_author (user_id, book_isbn)
VALUES (
    (SELECT id FROM users WHERE nickname = 'mykhailo_kots'),
    '978-966-01-0006-6'
)
RETURNING *;
```

## UPDATE запити:

Оновити статус коментаря з pending на rejected
```
UPDATE rate
SET status = 'rejected'
WHERE type = 'comment'
  AND status = 'pending'
  AND book_isbn = '978-966-01-0003-5'
  AND user_id = (SELECT id FROM users WHERE nickname = 'ivan_reader')
RETURNING *;
```

Оновити назву книги
```
UPDATE book
SET title = 'Хроніки Кібер-Києва: Перевидання'
WHERE isbn = '978-966-01-0003-5'
RETURNING *;
```

Прибрати номер телефону користувачу
```
UPDATE user_profile
SET phone = NULL
WHERE user_id = (SELECT id FROM users WHERE nickname = 'ivan_reader')
RETURNING *;
```

## DELETE запити:

Видалити книгу
```
DELETE FROM book
WHERE isbn = '978-966-01-0004-2'
RETURNING *;
```

Видалити підписку користувача на жанр
```
DELETE FROM on_genre_subscription
WHERE subscriber_id = (SELECT id FROM users WHERE nickname = 'ivan_reader')
  AND genre_id = (SELECT id FROM genre WHERE title = 'Фантастика' LIMIT 1)
RETURNING *;
```

Прибрати книгу з полиці
```
DELETE FROM book_on_shelf
WHERE book_isbn = '978-966-01-0001-1'
  AND shelf_id = (
      SELECT id FROM shelf
      WHERE title = 'Для натхнення'
        AND user_id = (SELECT id FROM users WHERE nickname = 'taras_writer')
      LIMIT 1
  )
RETURNING *;
```