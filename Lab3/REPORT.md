# Лабораторна робота №3 - OLTP запити

Із текстовою схемою бази даних та ER-діаграмою можна ознайомитись в [datamodel.md](.\data-model.md) та [ERD.mmd](.\ERD.mmd)

## Короткий опис:
В ході виконання роботи було створено 1 .sql файл з 12ма запитами: по 3 на кожен з типів

## Запити:

### SELECT запити:

#### Книги, які написані раніше 2025 року
```sql
SELECT isbm, publication_date, pages, language
FROM book_metadata
WHERE publication_date < '2025-01-01 00:00:00';
```
- Очікуваний результат: Таблиця з 3х книг, дата публікації котрих менша за 01.01.2025
- Скріншот тестів:
![](./test-screenshots/books-before-25.png)

#### Користувачі без аватарки
```sql
SELECT id, name, surname
FROM user_profile
WHERE avatar_image_url IS NULL;
```
- Очікуваний результат: Один користувач - Олена Пчілка
- Скріншот тестів:
![](./test-screenshots/users-w-o-avatar.png)

#### Відгуки, де текст довше 25 символів
```sql
SELECT user_id, book_isbn, text, rating, type, status
FROM rate
WHERE CHAR_LENGTH(text) > 25;
```
- Очікуваний результат: Таблиця з 3х відгуків
- Скріншот тестів:
![](./test-screenshots/rates-longer-25.png)


### INSERT запити:

#### Користувач 
```sql
INSERT INTO users (nickname, email, pass_hash)
VALUES ('mykhailo_kots', 'mykhailo@library.ua', '$2b$12$hashNewUser01');
RETURNING *;
```
- Очікуваний результат: Новий користувач з нікнеймом mykhailo_kots
- Скріншот тестів:
![](./test-screenshots/insert-user.png)

#### Книга
```sql
INSERT INTO book (isbn, title, status, subscription_level)
VALUES ('978-966-01-0006-6', 'Intermezzo', 'published', 'guest');
RETURNING *;
```
- Очікуваний результат: Нова книга Intermezzo з рівнем доступу guest
- Скріншот тестів:
![](./test-screenshots/insert-book.png)

#### Авторство книги за створеним користувачем
```sql
INSERT INTO book_author (user_id, book_isbn)
VALUES (
    (SELECT id FROM users WHERE nickname = 'mykhailo_kots'),
    '978-966-01-0006-6'
)
RETURNING *;
```
- Очікуваний результат: Книга Intermezzo тепер написана автором з ніком mykhailo_kots
- Скріншот тестів:
![](./test-screenshots/insert-book-author.png)

### UPDATE запити:

#### Оновити статус коментаря з pending на rejected
```
UPDATE rate
SET status = 'rejected'
WHERE type = 'comment'
  AND status = 'pending'
  AND book_isbn = '978-966-01-0003-5'
  AND user_id = (SELECT id FROM users WHERE nickname = 'ivan_reader')
RETURNING *;
```
- Очікуваний результат: Коментар Івана відхилено
- Скріншот тестів:
![](./test-screenshots/ivans_comment.png)
![](./test-screenshots/update-ivans-comment.png)

#### Оновити назву книги
```
UPDATE book
SET title = 'Хроніки Кібер-Києва: Перевидання'
WHERE isbn = '978-966-01-0003-5'
RETURNING *;
```
- Очікуваний результат: Назва книги змінилась на "Хроніки Кібер-Києва: Перевидання"
- Скріншот тестів:
![](./test-screenshots/update-book-title.png)

#### Прибрати номер телефону користувачу
```
UPDATE user_profile
SET phone = NULL
WHERE user_id = (SELECT id FROM users WHERE nickname = 'ivan_reader')
RETURNING *;
```
- Очікуваний результат: Номер телефону Івана було змінено з +380671111103
- Скріншот тестів:
![](./test-screenshots/ivan-profile.png)
![](./test-screenshots/update-ivans-phone.png)

### DELETE запити:

#### Видалити книгу
```
DELETE FROM book
WHERE isbn = '978-966-01-0004-2';
```
- Очікуваний результат: Книги Echoes of Eternity більше нема в базі
- Скріншот тестів:
![](./test-screenshots/book-bef-delete.png)
![](./test-screenshots/book_delete.png)

#### Видалити підписку користувача на жанр
```
DELETE FROM on_genre_subscription
WHERE subscriber_id = (SELECT id FROM users WHERE nickname = 'ivan_reader')
  AND genre_id = (SELECT id FROM genre WHERE title = 'Фантастика' LIMIT 1);
```
- Очікуваний результат: Користувач ivan_reader більше не підписан на жанр фантастики
- Скріншот тестів:
![](./test-screenshots/subscriptions.png)
![](./test-screenshots/subscription-delete.png)

#### Прибрати книгу з полиці
```
DELETE FROM book_on_shelf
WHERE book_isbn = '978-966-01-0001-1'
  AND shelf_id = (
      SELECT id FROM shelf
      WHERE title = 'Для натхнення'
        AND user_id = (SELECT id FROM users WHERE nickname = 'taras_writer')
      LIMIT 1
  );
```
- Очікуваний результат: Книгу з id 978-966-01-0001-1 було видалено з полиці "Для натхнення"
- Скріншот тестів:
![](./test-screenshots/remove-book-from-shelf.png)