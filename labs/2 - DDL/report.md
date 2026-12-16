# Лабораторна робота 2: Перетворення ER-діаграми на схему PostgreSQL

**Тема:** система бронювання квитків у кінотеатрі
**Виконали:** Даша (схема БД, `01_schema.sql`), Ліза (тестові дані, `02_seed.sql`, опис таблиць)

## Файли

| Файл | Що містить | Автор |
|---|---|---|
| [01_schema.sql](01_schema.sql) | `CREATE TABLE` для всіх 10 таблиць з PK, FK, UNIQUE, CHECK, DEFAULT | Даша |
| [02_seed.sql](02_seed.sql) | `INSERT` тестових даних у всі таблиці | Ліза |
| [tables.md](tables.md) | опис таблиць, стовпців, ключів і обмежень | Ліза |
| [erd.png](erd.png) | ER-діаграма з лабораторної роботи 1, за якою побудовано схему | Даша |
| [screenshots/tables.png](screenshots/tables.png) | створені таблиці в pgAdmin | Даша |

## Порядок запуску

1. Створити порожню базу даних (наприклад, `cinema`) у PostgreSQL 16.
2. pgAdmin -> Query Tool для цієї бази -> виконати `01_schema.sql` (на початку скрипту `DROP TABLE IF EXISTS`, тому його можна запускати повторно).
3. Виконати `02_seed.sql`.
4. Перевірка: `SELECT * FROM <таблиця>;` для кожної таблиці (результати в розділі 4 звіту).

## 1. Схема бази даних (CREATE TABLE)

Схема побудована за ER-діаграмою з лабораторної роботи 1 ([erd.png](erd.png)) і містить 10 таблиць.
Зв'язки "один до багатьох" реалізовані зовнішнім ключем на стороні "багато", зв'язок "багато до багатьох" між фільмами і жанрами - асоціативною таблицею `movie_genres`.

Файл: [01_schema.sql](01_schema.sql)

```sql
-- Лабораторна робота 2: схема БД "Кінотеатр"
-- Автор: Даша
-- Виконується автоматично при першому запуску docker compose
-- (або вручну в pgAdmin -> Query Tool)

DROP TABLE IF EXISTS payments, tickets, bookings, customers,
                     screenings, seats, halls, movie_genres, movies, genres CASCADE;

-- =========================================================
-- Частина 1: каталог і розклад
-- =========================================================

CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movies (
    movie_id     SERIAL PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    description  TEXT,
    duration_min INTEGER NOT NULL CHECK (duration_min BETWEEN 30 AND 300),
    age_rating   VARCHAR(3) NOT NULL CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+')),
    release_date DATE,
    deleted_at   TIMESTAMP          -- NULL = фільм у прокаті
);

CREATE TABLE movie_genres (
    movie_id INTEGER NOT NULL REFERENCES movies (movie_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES genres (genre_id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE halls (
    hall_id   SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE,
    hall_type VARCHAR(20) NOT NULL DEFAULT 'standard'
              CHECK (hall_type IN ('standard', 'imax', 'vip'))
);

CREATE TABLE seats (
    seat_id     SERIAL PRIMARY KEY,
    hall_id     INTEGER NOT NULL REFERENCES halls (hall_id) ON DELETE CASCADE,
    row_number  INTEGER NOT NULL CHECK (row_number > 0),
    seat_number INTEGER NOT NULL CHECK (seat_number > 0),
    seat_type   VARCHAR(20) NOT NULL DEFAULT 'standard'
                CHECK (seat_type IN ('standard', 'vip')),
    CONSTRAINT uq_seat_position UNIQUE (hall_id, row_number, seat_number)
);

CREATE TABLE screenings (
    screening_id SERIAL PRIMARY KEY,
    movie_id     INTEGER NOT NULL REFERENCES movies (movie_id),
    hall_id      INTEGER NOT NULL REFERENCES halls (hall_id),
    start_time   TIMESTAMP NOT NULL,
    base_price   NUMERIC(8, 2) NOT NULL CHECK (base_price > 0),
    CONSTRAINT uq_hall_start UNIQUE (hall_id, start_time)
);

-- =========================================================
-- Частина 2: клієнти і продажі
-- =========================================================

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%@%'),
    phone       VARCHAR(20),
    created_at  TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE bookings (
    booking_id  SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers (customer_id),
    status      VARCHAR(20) NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending', 'paid', 'cancelled')),
    created_at  TIMESTAMP NOT NULL DEFAULT now(),
    expires_at  TIMESTAMP NOT NULL,
    CONSTRAINT chk_expires_after_created CHECK (expires_at > created_at)
);

CREATE TABLE tickets (
    ticket_id    SERIAL PRIMARY KEY,
    booking_id   INTEGER NOT NULL REFERENCES bookings (booking_id) ON DELETE CASCADE,
    screening_id INTEGER NOT NULL REFERENCES screenings (screening_id),
    seat_id      INTEGER NOT NULL REFERENCES seats (seat_id),
    price        NUMERIC(8, 2) NOT NULL CHECK (price >= 0),
    CONSTRAINT uq_seat_per_screening UNIQUE (screening_id, seat_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL UNIQUE REFERENCES bookings (booking_id),
    amount     NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    method     VARCHAR(20) NOT NULL
               CHECK (method IN ('card', 'cash', 'apple_pay', 'google_pay')),
    paid_at    TIMESTAMP NOT NULL DEFAULT now()
);
```

Результат виконання в pgAdmin - створено 10 таблиць:

![Таблиці в pgAdmin](screenshots/tables.png)

## 2. Тестові дані (INSERT)

```sql
-- Лабораторна робота 2: тестові дані
-- Автор: Ліза
-- Порядок: genres -> movies -> movie_genres -> halls -> seats -> screenings
--          -> customers -> bookings -> tickets -> payments
-- Вставляємо БЕЗ явних id: SERIAL видає 1, 2, 3... по порядку.

-- TODO (Ліза): заповнити всі таблиці, мінімум 3-5 рядків у кожній

-- =========================================================
-- 1. Жанри
-- =========================================================

INSERT INTO genres (name) VALUES
('Фантастика'),
('Комедія'),
('Драма'),
('Пригоди'),
('Анімація');

-- =========================================================
-- 2. Фільми
-- =========================================================

INSERT INTO movies (title, description, duration_min, age_rating, release_date, deleted_at) VALUES
('Інтерстеллар', 'Науково-фантастична подорож крізь космос і час.', 169, '12+', '2014-11-07', NULL),
('Початок', 'Історія про проникнення у сни людей.', 148, '12+', '2010-07-16', NULL),
('1+1', 'Історія незвичайної дружби двох людей.', 112, '16+', '2011-11-02', NULL),
('Таємниця Коко', 'Пригоди хлопчика у світі музики та спогадів.', 105, '0+', '2017-11-22', NULL),
('Старий фільм', 'Фільм, який більше не демонструється.', 95, '6+', '2000-05-10', '2025-01-15 12:00:00');

-- =========================================================
-- 3. Зв’язок фільмів із жанрами
-- =========================================================

INSERT INTO movie_genres (movie_id, genre_id) VALUES
(1, 1),
(1, 4),
(2, 1),
(2, 3),
(3, 2),
(3, 3),
(4, 5),
(4, 4),
(5, 3);

-- =========================================================
-- 4. Зали
-- =========================================================

INSERT INTO halls (name, hall_type) VALUES
('Зал 1', 'standard'),
('Зал IMAX', 'imax'),
('VIP-зал', 'vip');

-- =========================================================
-- 5. Місця
-- У кожному залі 15 місць: 3 ряди по 5 місць.
-- У третьому ряду місця VIP.
-- =========================================================

INSERT INTO seats (hall_id, row_number, seat_number, seat_type)
SELECT
    h.hall_id,
    r.row_number,
    s.seat_number,
    CASE WHEN r.row_number = 3 THEN 'vip' ELSE 'standard' END
FROM halls h
CROSS JOIN generate_series(1, 3) AS r(row_number)
CROSS JOIN generate_series(1, 5) AS s(seat_number)
ORDER BY h.hall_id, r.row_number, s.seat_number;

-- =========================================================
-- 6. Сеанси
-- У кожному залі час початку різний.
-- Сеанси не перетинаються в межах одного залу.
-- =========================================================

INSERT INTO screenings (movie_id, hall_id, start_time, base_price) VALUES
(1, 1, '2026-12-15 10:00:00', 150.00),
(2, 1, '2026-12-15 14:00:00', 160.00),
(3, 2, '2026-12-15 11:00:00', 180.00),
(4, 2, '2026-12-15 15:00:00', 140.00),
(1, 3, '2026-12-16 18:00:00', 250.00);

-- =========================================================
-- 7. Клієнти
-- =========================================================

INSERT INTO customers (first_name, last_name, email, phone) VALUES
('Олена', 'Коваленко', 'olena.kovalenko@example.com', '+380501112233'),
('Андрій', 'Шевченко', 'andrii.shevchenko@example.com', '+380671234567'),
('Марія', 'Бондаренко', 'maria.bondarenko@example.com', '+380931234567'),
('Іван', 'Мельник', 'ivan.melnyk@example.com', '+380991234567'),
('Софія', 'Ткаченко', 'sofia.tkachenko@example.com', NULL);

-- =========================================================
-- 8. Бронювання
-- Кожне бронювання має строк дії 15 хвилин.
-- =========================================================

INSERT INTO bookings (customer_id, status, created_at, expires_at) VALUES
(1, 'paid',      '2026-12-10 10:00:00', '2026-12-10 10:15:00'),
(2, 'paid',      '2026-12-11 12:00:00', '2026-12-11 12:15:00'),
(3, 'pending',   '2026-12-14 18:00:00', '2026-12-14 18:15:00'),
(4, 'cancelled', '2026-12-12 15:00:00', '2026-12-12 15:15:00'),
(5, 'paid',      '2026-12-13 16:00:00', '2026-12-13 16:15:00');

-- =========================================================
-- 9. Квитки
-- Ціни відповідають базовій ціні сеансу.
-- Для VIP-місця застосовано коефіцієнт 1.5.
-- =========================================================

INSERT INTO tickets (booking_id, screening_id, seat_id, price) VALUES
-- Бронювання 1: два квитки на перший сеанс
(1, 1, 1, 150.00),
(1, 1, 2, 150.00),

-- Бронювання 2: два квитки на сеанс в IMAX
(2, 3, 16, 180.00),
(2, 3, 17, 180.00),
-- Бронювання 3: одне місце на другий сеанс
(3, 2, 6, 160.00),

-- Бронювання 4: одне VIP-місце на п'ятий сеанс
(4, 5, 43, 375.00),

-- Бронювання 5: два квитки на четвертий сеанс
(5, 4, 21, 140.00),
(5, 4, 22, 140.00);

-- =========================================================
-- 10. Оплати
-- Оплата створюється лише для оплачених бронювань.
-- Сума дорівнює сумі квитків відповідного бронювання.
-- =========================================================

INSERT INTO payments (booking_id, amount, method, paid_at) VALUES
(1, 300.00, 'card',       '2026-12-10 10:05:00'),
(2, 360.00, 'apple_pay',  '2026-12-11 12:05:00'),
(5, 280.00, 'google_pay', '2026-12-13 16:05:00');

-- Кінець тестового наповнення БД.
```

Файл: [02_seed.sql](02_seed.sql)

## 3. Опис схеми

Файл: [tables.md](tables.md)

### 3.1. Загальна інформація

База даних призначена для системи бронювання та продажу квитків у кінотеатрі.

Вона зберігає інформацію про фільми, жанри, кінозали, місця, сеанси, клієнтів, бронювання, квитки та платежі.

База даних складається з 10 таблиць.

### 3.2. Опис таблиць

#### 3.2.1. genres - Жанри фільмів

Зберігає перелік жанрів фільмів.

| Поле | Тип даних | Опис |
|---|---|---|
| genre_id | SERIAL | Первинний ключ |
| name | VARCHAR(50) | Назва жанру, обов'язкова та унікальна |

#### 3.2.2. movies - Фільми

Зберігає інформацію про фільми, які демонструються в кінотеатрі.

| Поле | Тип даних | Опис |
|---|---|---|
| movie_id | SERIAL | Первинний ключ |
| title | VARCHAR(200) | Назва фільму |
| description | TEXT | Опис фільму, необов'язковий |
| duration_min | INTEGER | Тривалість у хвилинах (від 30 до 300) |
| age_rating | VARCHAR(3) | Віковий рейтинг: 0+, 6+, 12+, 16+ або 18+ |
| release_date | DATE | Дата виходу фільму, необов'язкова |
| deleted_at | TIMESTAMP | Дата видалення; NULL означає, що фільм активний |

#### 3.2.3. movie_genres - Зв'язок фільмів із жанрами

Реалізує зв'язок багато-до-багатьох між фільмами та жанрами.

| Поле | Тип даних | Опис |
|---|---|---|
| movie_id | INTEGER | Зовнішній ключ на movies |
| genre_id | INTEGER | Зовнішній ключ на genres |

Первинний ключ складається з двох полів: `movie_id` та `genre_id`.

#### 3.2.4. halls - Кінозали

Зберігає інформацію про кінозали.

| Поле | Тип даних | Опис |
|---|---|---|
| hall_id | SERIAL | Первинний ключ |
| name | VARCHAR(50) | Назва залу, обов'язкова та унікальна |
| hall_type | VARCHAR(20) | Тип залу: standard, imax або vip; за замовчуванням standard |

#### 3.2.5. seats - Місця в залах

Зберігає інформацію про місця в кожному кінозалі.

| Поле | Тип даних | Опис |
|---|---|---|
| seat_id | SERIAL | Первинний ключ |
| hall_id | INTEGER | Обов'язковий зовнішній ключ на halls з ON DELETE CASCADE |
| row_number | INTEGER | Номер ряду, більший за 0 |
| seat_number | INTEGER | Номер місця, більший за 0 |
| seat_type | VARCHAR(20) | Тип місця: standard або vip; за замовчуванням standard |

Для одного залу не може існувати двох місць з однаковими номерами ряду та місця.

#### 3.2.6. screenings - Кіносеанси

Зберігає інформацію про заплановані покази фільмів.

| Поле | Тип даних | Опис |
|---|---|---|
| screening_id | SERIAL | Первинний ключ |
| movie_id | INTEGER | Обов'язковий зовнішній ключ на movies |
| hall_id | INTEGER | Обов'язковий зовнішній ключ на halls |
| start_time | TIMESTAMP | Дата та час початку сеансу |
| base_price | NUMERIC(8,2) | Базова ціна квитка, більша за 0 |

У межах одного залу не може бути двох сеансів з однаковим часом початку.

#### 3.2.7. customers - Клієнти

Зберігає інформацію про користувачів системи бронювання.

| Поле | Тип даних | Опис |
|---|---|---|
| customer_id | SERIAL | Первинний ключ |
| first_name | VARCHAR(50) | Обов'язкове ім'я клієнта |
| last_name | VARCHAR(50) | Обов'язкове прізвище клієнта |
| email | VARCHAR(100) | Обов'язкова унікальна електронна адреса, яка містить @ |
| phone | VARCHAR(20) | Номер телефону, необов'язковий |
| created_at | TIMESTAMP | Дата створення запису, за замовчуванням поточний час |

#### 3.2.8. bookings - Бронювання

Зберігає інформацію про бронювання квитків клієнтами.

| Поле | Тип даних | Опис |
|---|---|---|
| booking_id | SERIAL | Первинний ключ |
| customer_id | INTEGER | Обов'язковий зовнішній ключ на customers |
| status | VARCHAR(20) | Статус: pending, paid або cancelled; за замовчуванням pending |
| created_at | TIMESTAMP | Дата створення бронювання, за замовчуванням поточний час |
| expires_at | TIMESTAMP | Час завершення бронювання, має бути пізніше за created_at |

#### 3.2.9. tickets - Квитки

Зберігає інформацію про придбані або заброньовані місця на сеанси.

| Поле | Тип даних | Опис |
|---|---|---|
| ticket_id | SERIAL | Первинний ключ |
| booking_id | INTEGER | Обов'язковий зовнішній ключ на bookings з ON DELETE CASCADE |
| screening_id | INTEGER | Обов'язковий зовнішній ключ на screenings |
| seat_id | INTEGER | Обов'язковий зовнішній ключ на seats |
| price | NUMERIC(8,2) | Ціна квитка, не менша за 0 |

Комбінація `screening_id` та `seat_id` має бути унікальною. Це забезпечує правило, за яким одне місце на конкретний сеанс може бути продане лише один раз.

#### 3.2.10. payments - Платежі

Зберігає інформацію про оплату бронювань.

| Поле | Тип даних | Опис |
|---|---|---|
| payment_id | SERIAL | Первинний ключ |
| booking_id | INTEGER | Обов'язковий унікальний зовнішній ключ на bookings |
| amount | NUMERIC(10,2) | Сума платежу, більша за 0 |
| method | VARCHAR(20) | Спосіб оплати: card, cash, apple_pay або google_pay |
| paid_at | TIMESTAMP | Дата та час оплати, за замовчуванням поточний час |

Одне бронювання може мати лише один платіж.

### 3.3. Основні зв'язки між таблицями

- `movies` та `genres` - багато-до-багатьох через `movie_genres`.
- `halls` та `seats` - один-до-багатьох.
- `movies` та `screenings` - один-до-багатьох.
- `halls` та `screenings` - один-до-багатьох.
- `customers` та `bookings` - один-до-багатьох.
- `bookings` та `tickets` - один-до-багатьох.
- `screenings` та `tickets` - один-до-багатьох.
- `seats` та `tickets` - один-до-багатьох.
- `bookings` та `payments` - один-до-одного.

### 3.4. Обмеження цілісності даних

У базі даних використовуються:

- PRIMARY KEY - для унікальної ідентифікації записів.
- FOREIGN KEY - для встановлення зв'язків між таблицями.
- NOT NULL - для обов'язкових полів.
- UNIQUE - для забезпечення унікальності значень.
- CHECK - для перевірки допустимих значень і діапазонів.
- DEFAULT - для автоматичного встановлення значень за замовчуванням.
- SERIAL - для автоматичного створення ідентифікаторів.

### 3.5. Висновок

У результаті створено структуру бази даних системи бронювання квитків у кінотеатр. Вона складається з 10 пов'язаних таблиць і забезпечує збереження інформації про фільми, сеанси, зали, клієнтів, бронювання, квитки та платежі. Обмеження цілісності допомагають підтримувати узгодженість і правильність даних.

## 4. Перевірка даних (SELECT *)

Кожну таблицю перевірено запитом `SELECT *` після виконання `01_schema.sql` і `02_seed.sql`. Усі вставки виконались без порушень обмежень, у кожній таблиці щонайменше 3 рядки.

### genres

```
cinema=# SELECT * FROM genres;
 genre_id |    name    
----------+------------
        1 | Фантастика
        2 | Комедія
        3 | Драма
        4 | Пригоди
        5 | Анімація
(5 rows)
```

### movies

Стовпець `description` не показано, щоб таблиця поміщалася на сторінку.

```
cinema=# SELECT movie_id, title, duration_min, age_rating, release_date, deleted_at FROM movies;
 movie_id |     title     | duration_min | age_rating | release_date |     deleted_at      
----------+---------------+--------------+------------+--------------+---------------------
        1 | Інтерстеллар  |          169 | 12+        | 2014-11-07   | 
        2 | Початок       |          148 | 12+        | 2010-07-16   | 
        3 | 1+1           |          112 | 16+        | 2011-11-02   | 
        4 | Таємниця Коко |          105 | 0+         | 2017-11-22   | 
        5 | Старий фільм  |           95 | 6+         | 2000-05-10   | 2025-01-15 12:00:00
(5 rows)
```

### movie_genres

```
cinema=# SELECT * FROM movie_genres;
 movie_id | genre_id 
----------+----------
        1 |        1
        1 |        4
        2 |        1
        2 |        3
        3 |        2
        3 |        3
        4 |        5
        4 |        4
        5 |        3
(9 rows)
```

### halls

```
cinema=# SELECT * FROM halls;
 hall_id |   name   | hall_type 
---------+----------+-----------
       1 | Зал 1    | standard
       2 | Зал IMAX | imax
       3 | VIP-зал  | vip
(3 rows)
```

### seats

У таблиці 45 місць, нижче перші 10 і кількість місць по залах.

```
cinema=# SELECT * FROM seats ORDER BY seat_id LIMIT 10;
 seat_id | hall_id | row_number | seat_number | seat_type 
---------+---------+------------+-------------+-----------
       1 |       1 |          1 |           1 | standard
       2 |       1 |          1 |           2 | standard
       3 |       1 |          1 |           3 | standard
       4 |       1 |          1 |           4 | standard
       5 |       1 |          1 |           5 | standard
       6 |       1 |          2 |           1 | standard
       7 |       1 |          2 |           2 | standard
       8 |       1 |          2 |           3 | standard
       9 |       1 |          2 |           4 | standard
      10 |       1 |          2 |           5 | standard
(10 rows)

cinema=# SELECT hall_id, count(*) AS seats FROM seats GROUP BY hall_id ORDER BY hall_id;
 hall_id | seats 
---------+-------
       1 |    15
       2 |    15
       3 |    15
(3 rows)
```

### screenings

```
cinema=# SELECT * FROM screenings;
 screening_id | movie_id | hall_id |     start_time      | base_price 
--------------+----------+---------+---------------------+------------
            1 |        1 |       1 | 2026-12-15 10:00:00 |     150.00
            2 |        2 |       1 | 2026-12-15 14:00:00 |     160.00
            3 |        3 |       2 | 2026-12-15 11:00:00 |     180.00
            4 |        4 |       2 | 2026-12-15 15:00:00 |     140.00
            5 |        1 |       3 | 2026-12-16 18:00:00 |     250.00
(5 rows)
```

### customers

```
cinema=# SELECT * FROM customers;
 customer_id | first_name | last_name  |             email             |     phone     |         created_at         
-------------+------------+------------+-------------------------------+---------------+----------------------------
           1 | Олена      | Коваленко  | olena.kovalenko@example.com   | +380501112233 | 2026-12-15 09:48:31.721005
           2 | Андрій     | Шевченко   | andrii.shevchenko@example.com | +380671234567 | 2026-12-15 09:48:31.721005
           3 | Марія      | Бондаренко | maria.bondarenko@example.com  | +380931234567 | 2026-12-15 09:48:31.721005
           4 | Іван       | Мельник    | ivan.melnyk@example.com       | +380991234567 | 2026-12-15 09:48:31.721005
           5 | Софія      | Ткаченко   | sofia.tkachenko@example.com   |               | 2026-12-15 09:48:31.721005
(5 rows)
```

### bookings

```
cinema=# SELECT * FROM bookings;
 booking_id | customer_id |  status   |     created_at      |     expires_at      
------------+-------------+-----------+---------------------+---------------------
          1 |           1 | paid      | 2026-12-10 10:00:00 | 2026-12-10 10:15:00
          2 |           2 | paid      | 2026-12-11 12:00:00 | 2026-12-11 12:15:00
          3 |           3 | pending   | 2026-12-14 18:00:00 | 2026-12-14 18:15:00
          4 |           4 | cancelled | 2026-12-12 15:00:00 | 2026-12-12 15:15:00
          5 |           5 | paid      | 2026-12-13 16:00:00 | 2026-12-13 16:15:00
(5 rows)
```

### tickets

```
cinema=# SELECT * FROM tickets;
 ticket_id | booking_id | screening_id | seat_id | price  
-----------+------------+--------------+---------+--------
         1 |          1 |            1 |       1 | 150.00
         2 |          1 |            1 |       2 | 150.00
         3 |          2 |            3 |      16 | 180.00
         4 |          2 |            3 |      17 | 180.00
         5 |          3 |            2 |       6 | 160.00
         6 |          4 |            5 |      43 | 375.00
         7 |          5 |            4 |      21 | 140.00
         8 |          5 |            4 |      22 | 140.00
(8 rows)
```

### payments

```
cinema=# SELECT * FROM payments;
 payment_id | booking_id | amount |   method   |       paid_at       
------------+------------+--------+------------+---------------------
          1 |          1 | 300.00 | card       | 2026-12-10 10:05:00
          2 |          2 | 360.00 | apple_pay  | 2026-12-11 12:05:00
          3 |          5 | 280.00 | google_pay | 2026-12-13 16:05:00
(3 rows)
```

