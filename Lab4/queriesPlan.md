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

```

#### Усі користувачі та їхні підписки
```

```

#### Усі жанри та їхні батьківські категорії
```

```

## Запити з підзапитами

#### Користувачі та кількість їхніх відгуків
```

```

#### Книги, обсяг яких перевищує середній по бібліотеці
```

```

#### Користувачі, які ще не написали жодної книги
```

```