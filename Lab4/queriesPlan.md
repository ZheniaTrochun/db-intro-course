## Агрегаційні запити

#### Загальна статистика книг і сторінок у бібліотеці
```
SELECT
    COUNT(*)                AS total_books,
    SUM(pages)              AS total_pages,
    ROUND(AVG(pages), 1)    AS avg_pages,
    MIN(pages)              AS min_pages,
    MAX(pages)              AS max_pages
FROM book_metadata;
```

#### Кількість книг за кожним статусом публікації
```
SELECT
    status,
    COUNT(*) AS books_count
FROM book
GROUP BY status;
```

#### Книги з середнім рейтингом > 4
```
SELECT
    book_isbn,
    COUNT(rating)           AS reviews_count,
    ROUND(AVG(rating), 2)   AS avg_rating
FROM rate
WHERE rating IS NOT NULL
GROUP BY book_isbn
HAVING AVG(rating) >= 4.0;
```

#### Кількість написаних книг у кожного автора в порядку спадання
```
SELECT
    u.nickname,
    COUNT(ba.book_isbn) AS books_written
FROM users u
JOIN book_author ba ON u.id = ba.user_id
GROUP BY u.nickname
ORDER BY books_written DESC;
```

## Запити з різними типами JOIN
 
#### Список опублікованих книг із їхніми авторами
```
SELECT
    b.isbn,
    b.title     AS book_title,
    u.nickname  AS author_nickname
FROM book b
INNER JOIN book_author ba ON b.isbn = ba.book_isbn
INNER JOIN users u ON ba.user_id = u.id
WHERE b.status = 'published';
```

#### Усі користувачі та їхні підписки
```
SELECT
    u.nickname,
    u.role,
    us.plan AS subscription_plan,
    us.next_pay
FROM users u
LEFT JOIN user_subscription us ON u.id = us.user_id;
```

#### Усі піджанри та їхні батьківські категорії
```
SELECT
    child.title     AS genre_title,
    parent.title    AS parent_genre_title
FROM genre parent
RIGHT JOIN genre child ON child.parent_genre_id = parent.id;
```

## Запити з підзапитами

#### Користувачі та кількість їхніх відгуків
```
SELECT
    u.nickname,
    u.role,
    (SELECT COUNT(*)
     FROM rate r
     WHERE r.user_id = u.id) AS total_rates
FROM users u;
```

#### Книги, обсяг яких перевищує середній по бібліотеці
```
SELECT
    b.title,
    bm.pages
FROM book b
JOIN book_metadata bm ON b.isbn = bm.book_isbn
WHERE bm.pages > (
    SELECT AVG(pages)
    FROM book_metadata
);
```

#### Користувачі, які ще не написали жодної книги
```
SELECT
    id,
    nickname,
    email
FROM users
WHERE id NOT IN (
    SELECT DISTINCT user_id
    FROM book_author
);
```