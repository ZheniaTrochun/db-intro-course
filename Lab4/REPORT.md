# Лабораторна робота №3 - OLTP запити

Із текстовою схемою бази даних та ER-діаграмою можна ознайомитись в [datamodel.md](.\data-model.md) та [ERD.mmd](.\ERD.mmd)

## Короткий опис:
В ході виконання роботи було створено 1 .sql файл з 10ма запитами: 4 агрегаційні запити та по 3 запити з підзапитами та JOIN'ами 

## Запити:

### Агрегаційні запити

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
- Очікуваний результат: Один запис в якому є такі пункти: загальна кількість книг, загальна кількість сторінок в усіх книгах всієї бази, середня кількість сторінок на книгу, мінімальна та максимальна кількість сторінок в книзі
- Скріншот тестів:
![](./test-screenshots/avg-metadata.png)

#### Кількість книг за кожним статусом публікації
```
SELECT
    status,
    COUNT(*) AS books_count
FROM book
GROUP BY status;
```
- Очікуваний результат: 3 записи, на кожен викорристаний в тестових даних статус книги навпроти кожного статусу - кількість книг з ним
- Скріншот тестів:
![](./test-screenshots/book_statuses.png)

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
- Очікуваний результат: 4 записи, в яких відмічені книги з середнім рейтингом > 4 та кількість відгуків на книгу
- Скріншот тестів:
![](./test-screenshots/avg-rating-more-4.png)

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
- Очікуваний результат: 5 записів, з кількістю написаних кожним автором книг
- Скріншот тестів:
![](./test-screenshots/books-written.png)

### Запити з різними типами JOIN
 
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
- Очікуваний результат: 6 записів, в яких вказані книги і відповідно до кожної вказан автор
- Скріншот тестів:
![](./test-screenshots/publ-books-writen-by.png)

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
- Очікуваний результат: список усіх користувачів (7 записів) з їхнем рівнем підписки та датою наступного платежу
- Скріншот тестів:
![](./test-screenshots/users-with-subscriptions.png)

#### Усі піджанри та їхні батьківські категорії
```
SELECT
    child.title     AS genre_title,
    parent.title    AS parent_genre_title
FROM genre parent
RIGHT JOIN genre child ON child.parent_genre_id = parent.id;
```
- Очікуваний результат: 6 записів з усіма жанрами та їхніми батьківськими категоріями (для кореневих - NULL)
- Скріншот тестів:
![](./test-screenshots/genres-with-subgenres.png)

### Запити з підзапитами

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
- Очікуваний результат: 7 записів — список усіх користувачів із їхньою роллю та загальною кількістю залишених відгуків і коментарів
- Скріншот тестів:
![](./test-screenshots/users-rates.png)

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
- Очікуваний результат: 3 записи з назвами книг та кількістю сторінок, обсяг яких більший за середній по базі (~309.1 сторінок)
- Скріншот тестів:
![](./test-screenshots/pages-more-then-avg.png)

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
- Очікуваний результат: 2 записи з даними користувачів, які не є авторами жодної книги
- Скріншот тестів:
![](./test-screenshots/users-w-o-books.png)