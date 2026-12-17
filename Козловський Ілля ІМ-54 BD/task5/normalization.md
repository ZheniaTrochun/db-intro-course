# Лабораторна робота 5. Нормалізація бази даних

Виконав: Козловський Ілля Олегович, група ІМ-54  
Тема: система прокату фільмів

## 1. Файли та порядок запуску

Запускати в окремій порожній базі PostgreSQL у такому порядку:

| № | Файл | Що робить |
|---|---|---|
| 1 | `lab5_1_setup.sql` | Схема з лабораторної 2 і дані, а також ненормалізовані стовпці у `film` |
| 2 | `lab5_2_to_1nf.sql` | Перехід до 1NF |
| 3 | `lab5_3_to_2nf.sql` | Перехід до 2NF |
| 4 | `lab5_4_to_3nf.sql` | Перехід до 3NF |
| 5 | `lab5_5_check.sql` | Перевірка, що дані не втрачено |

`lab5_final_schema.sql` створює кінцеву схему в 3NF одразу, без проміжних кроків. Його слід запускати окремо: він спочатку видаляє старі таблиці.

## 2. Аналіз схеми з лабораторної 2

Функціональні залежності кожної таблиці:

| Таблиця | Функціональні залежності | Нормальна форма |
|---|---|---|
| customer | customer_id → first_name, last_name, phone, email, registered_at; phone → customer_id; email → customer_id (якщо email вказано) | 3NF |
| film | film_id → title, release_year, duration_min, age_rating, daily_rate | 3NF |
| genre | genre_id → name; name → genre_id | 3NF |
| film_genre | неключових атрибутів немає, ключ (film_id, genre_id) | 3NF |
| copy | copy_id → film_id, inventory_number, format, status; inventory_number → copy_id | 3NF |
| rental | rental_id → customer_id, copy_id, rented_at, due_at, returned_at, daily_rate | 3NF |
| payment | payment_id → rental_id, amount, type, method, paid_at | 3NF |

Усі стовпці атомарні, часткових і транзитивних залежностей немає. Тому початкові 7 таблиць уже в 3NF.

`rental.daily_rate` не є дублюванням `film.daily_rate`: це ціна на момент видачі. Після зміни ціни фільму значення відрізняються, тому залежності copy_id → daily_rate у таблиці `rental` немає.

## 3. Розширення схеми та проблемна таблиця

Щоб показати всі етапи нормалізації, схему розширено новою вимогою: зберігати режисерів фільму та студію. У першому варіанті всі нові дані додано прямо в таблицю `film`:

```sql
ALTER TABLE film
    ADD COLUMN directors      TEXT,
    ADD COLUMN studio_name    VARCHAR(100),
    ADD COLUMN studio_country VARCHAR(50);
```

Таблиця **film**, ключ `film_id` (показано лише частину стовпців):

| film_id | title | directors | studio_name | studio_country |
|---|---|---|---|---|
| 1 | Матриця | Лана Вачовскі, 1965; Ліллі Вачовскі, 1967 | Warner Bros. | США |
| 2 | Початок | Крістофер Нолан, 1970 | Warner Bros. | США |
| 3 | Інтерстеллар | Крістофер Нолан, 1970 | Paramount Pictures | США |
| 4 | Шрек | Вікі Дженсон, 1960; Ендрю Адамсон, 1966 | DreamWorks Animation | США |
| 5 | Тіні забутих предків | Сергій Параджанов, 1924 | Кіностудія ім. Довженка | Україна |
| 6 | Титанік | Джеймс Кемерон, 1954 | 20th Century Fox | США |
| 7 | Дюна | Дені Вільнев, 1967 | Legendary Pictures | США |

Припущення: у фільму одна основна студія, імена режисерів і назви студій не повторюються.

### Функціональні залежності

- film_id → title, release_year, duration_min, age_rating, daily_rate, directors, studio_name
- studio_name → studio_country
- director_name → director_birth_year (прихована всередині списку `directors`)

Залежність film_id → studio_country до мінімального набору не входить, бо випливає з перших двох.

### Аномалії

- **Оновлення:** рік народження Крістофера Нолана записано у двох рядках. Якщо виправити лише один, дані суперечитимуть одні одним. Те саме з країною Warner Bros.
- **Вставка:** не можна додати режисера або студію, доки немає їхнього фільму.
- **Видалення:** якщо видалити «Тіні забутих предків», зникнуть дані про Сергія Параджанова та Кіностудію ім. Довженка.

### Нормальна форма

Таблиця **не відповідає навіть 1NF**, бо `directors` містить список значень. Також є транзитивна залежність film_id → studio_name → studio_country, яка порушує 3NF.

## 4. Перехід до 1NF

**Проблема:** стовпець `directors` неатомарний.

**Рішення:** винести режисерів в окрему таблицю, один рядок на пару «фільм – режисер».

| Таблиця | Стовпці | Ключ |
|---|---|---|
| film | film_id, title, release_year, duration_min, age_rating, daily_rate, studio_name, studio_country | film_id |
| film_director | film_id, director_name, director_birth_year | (film_id, director_name) |

```sql
BEGIN;

CREATE TABLE film_director (
    film_id             INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    director_name       VARCHAR(100) NOT NULL,
    director_birth_year SMALLINT NOT NULL,
    PRIMARY KEY (film_id, director_name)
);

INSERT INTO film_director (film_id, director_name, director_birth_year)
SELECT f.film_id,
       split_part(d.item, ', ', 1),
       split_part(d.item, ', ', 2)::SMALLINT
FROM film f
CROSS JOIN LATERAL string_to_table(f.directors, '; ') AS d(item);

ALTER TABLE film DROP COLUMN directors;

COMMIT;
```

**Результат:** усі значення атомарні, обидві таблиці в 1NF. Таблиця `film` має простий ключ, тому вона одразу і в 2NF.

## 5. Перехід до 2NF

**Проблема:** у `film_director` ключ складений, а director_name → director_birth_year. Рік народження залежить лише від частини ключа, тобто це часткова залежність.

**Рішення:** винести режисера в таблицю `director`, а у `film_director` залишити тільки зв'язок.

| Таблиця | Стовпці | Ключ |
|---|---|---|
| film | без змін | film_id |
| director | director_id, full_name, birth_year | director_id |
| film_director | film_id, director_id | (film_id, director_id) |

```sql
BEGIN;

CREATE TABLE director (
    director_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL UNIQUE,
    birth_year  SMALLINT NOT NULL CHECK (birth_year BETWEEN 1800 AND 2100)
);

INSERT INTO director (full_name, birth_year)
SELECT director_name, director_birth_year
FROM film_director
GROUP BY director_name, director_birth_year
ORDER BY MIN(film_id), director_birth_year;

ALTER TABLE film_director ADD COLUMN director_id INTEGER REFERENCES director(director_id);

UPDATE film_director fd
SET director_id = d.director_id
FROM director d
WHERE d.full_name = fd.director_name;

ALTER TABLE film_director DROP CONSTRAINT film_director_pkey;
ALTER TABLE film_director
    DROP COLUMN director_name,
    DROP COLUMN director_birth_year,
    ALTER COLUMN director_id SET NOT NULL,
    ADD PRIMARY KEY (film_id, director_id);

COMMIT;
```

**Результат:** часткових залежностей немає. Рік народження кожного режисера зберігається один раз, режисера можна додати без фільму й не втратити разом із фільмом.

## 6. Перехід до 3NF

**Проблема:** у `film` є транзитивна залежність film_id → studio_name → studio_country. Країна залежить від неключового стовпця.

**Рішення:** винести студію в таблицю `studio`, а у `film` залишити зовнішній ключ.

| Таблиця | Стовпці | Ключ |
|---|---|---|
| film | film_id, title, release_year, duration_min, age_rating, daily_rate, studio_id | film_id |
| studio | studio_id, name, country | studio_id |
| director | без змін | director_id |
| film_director | без змін | (film_id, director_id) |

```sql
BEGIN;

CREATE TABLE studio (
    studio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    country   VARCHAR(50) NOT NULL
);

INSERT INTO studio (name, country)
SELECT studio_name, studio_country
FROM film
GROUP BY studio_name, studio_country
ORDER BY MIN(film_id);

ALTER TABLE film ADD COLUMN studio_id INTEGER REFERENCES studio(studio_id);

UPDATE film f
SET studio_id = s.studio_id
FROM studio s
WHERE s.name = f.studio_name;

ALTER TABLE film
    ALTER COLUMN studio_id SET NOT NULL,
    DROP COLUMN studio_name,
    DROP COLUMN studio_country;

COMMIT;
```

**Результат:** країна кожної студії зберігається один раз, транзитивних залежностей немає.

## 7. Кінцева схема

Функціональні залежності нових і змінених таблиць:

| Таблиця | Функціональні залежності | Нормальна форма |
|---|---|---|
| film | film_id → title, release_year, duration_min, age_rating, daily_rate, studio_id | 3NF |
| studio | studio_id → name, country; name → studio_id | 3NF |
| director | director_id → full_name, birth_year; full_name → director_id | 3NF |
| film_director | неключових атрибутів немає | 3NF |

Таблиці `customer`, `genre`, `film_genre`, `copy`, `rental` і `payment` не змінювались і залишаються в 3NF. Усього в схемі 10 таблиць.

### Оновлена ER-діаграма

![Оновлена ER-діаграма](lab5_er_diagram.png)

Фільм має одну студію та щонайменше одного режисера. Режисер може зняти багато фільмів, тому зв'язок M:N реалізовано через `film_director`. Наявність хоча б одного режисера схема сама не перевіряє.

### CREATE TABLE для нових і змінених таблиць

```sql
CREATE TABLE studio (
    studio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    country   VARCHAR(50) NOT NULL
);

CREATE TABLE film (
    film_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    release_year SMALLINT NOT NULL CHECK (release_year BETWEEN 1888 AND 2100),
    duration_min SMALLINT NOT NULL CHECK (duration_min > 0),
    age_rating   SMALLINT NOT NULL DEFAULT 0 CHECK (age_rating BETWEEN 0 AND 18),
    daily_rate   NUMERIC(8,2) NOT NULL CHECK (daily_rate > 0),
    studio_id    INTEGER NOT NULL REFERENCES studio(studio_id)
);

CREATE TABLE director (
    director_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL UNIQUE,
    birth_year  SMALLINT NOT NULL CHECK (birth_year BETWEEN 1800 AND 2100)
);

CREATE TABLE film_director (
    film_id     INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    director_id INTEGER NOT NULL REFERENCES director(director_id),
    PRIMARY KEY (film_id, director_id)
);
```

Повний скрипт з усіма таблицями й даними: `lab5_final_schema.sql`.

## 8. Перевірка

`lab5_5_check.sql` з'єднує нові таблиці та відновлює початковий вигляд даних. Результат збігається з таблицею з розділу 3, тобто під час декомпозиції нічого не втрачено.

| Таблиця | Рядків |
|---|---|
| customer | 6 |
| film | 7 |
| studio | 6 |
| director | 8 |
| film_director | 9 |
| genre | 6 |
| film_genre | 13 |
| copy | 9 |
| rental | 8 |
| payment | 7 |

Схема й дані після кроків 1–4 однакові з тими, що створює `lab5_final_schema.sql`. Запити з лабораторної 4 на новій схемі повертають ті самі результати.
