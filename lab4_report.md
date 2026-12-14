<div align="center">

Міністерство освіти і науки України  
Національний технічний університет України  
«Київський політехнічний інститут імені Ігоря Сікорського»  
Факультет інформатики та обчислювальної техніки  
Кафедра обчислювальної техніки

<br>

# Лабораторна робота №4  
## з дисципліни «Бази даних»  
### на тему: «Аналітичні SQL-запити (OLAP)»

</div>

| | |
| :--- | :--- |
| **Виконав:** | студент групи ІМ-55, Зазуля В.І. |
| **Перевірив:** | Хмельницький А.А. |
| **Рік:** | Київ 2026 |

---

## 1. Огляд структури бази даних

Аналітичні запити виконуються на базі даних платформи каталогізації кінофільмів, оцінювання та обліку списків перегляду (спроєктованій і наповненій у лабораторних роботах №2 та №3).

Схема складається з 9 нормалізованих таблиць у PostgreSQL:

| № | Таблиця | Первинний ключ (PK) | Зовнішні ключі (FK) та обмеження | Призначення |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `"user"` | `user_id` (`UUID`) | `UNIQUE(username)`, `UNIQUE(email)` | Облікові записи користувачів платформи |
| 2 | `movie` | `movie_id` (`UUID`) | `CHECK(release_year >= 1888)`, `CHECK(duration_minutes > 0)` | Каталог фільмів і їхні метадані |
| 3 | `genre` | `genre_id` (`INT`) | `UNIQUE(name)` | Словник кінематографічних жанрів |
| 4 | `person` | `person_id` (`INT`) | — | Довідник діячів кіно (режисери, актори) |
| 5 | `rating` | `rating_id` (`BIGINT`) | `user_id -> "user"`, `movie_id -> movie`, `CHECK(score BETWEEN 1 AND 10)`, `UNIQUE(user_id, movie_id)` | Оцінки фільмів користувачами |
| 6 | `user_movie_status` | `status_id` (`BIGINT`) | `user_id -> "user"`, `movie_id -> movie`, `CHECK(status IN ('WATCH_LATER', 'WATCHED'))`, `UNIQUE(user_id, movie_id)` | Списки відстеження перегляду |
| 7 | `movie_genre` | `(movie_id, genre_id)` | `movie_id -> movie`, `genre_id -> genre` | Зв'язок M:N між фільмами та жанрами |
| 8 | `movie_director` | `(movie_id, person_id)` | `movie_id -> movie`, `person_id -> person` | Зв'язок M:N між фільмами та режисерами |
| 9 | `movie_actor` | `(movie_id, person_id)` | `movie_id -> movie`, `person_id -> person` | Зв'язок M:N між фільмами та акторами |

Усі SQL-запити цієї роботи збережено у файлі [`lab4.sql`](./lab4.sql).

---

## 2. Виконання та аналіз аналітичних запитів (OLAP)

### 2.1. Агрегаційні запити (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`)

#### Запит 1: Зведена статистика по каталогу фільмів (базова агрегація)

- **Мета запиту:** отримати загальні кількісні показники каталогу фільмів — загальну кількість стрічок, сумарну, середню, мінімальну та максимальну тривалість, а також найдавніший і найновіший рік випуску.
- **SQL-код:**

```sql
SELECT
    COUNT(*) AS total_movies,
    SUM(duration_minutes) AS total_duration_minutes,
    ROUND(AVG(duration_minutes), 2) AS avg_duration_minutes,
    MIN(duration_minutes) AS min_duration_minutes,
    MAX(duration_minutes) AS max_duration_minutes,
    MIN(release_year) AS earliest_year,
    MAX(release_year) AS latest_year
FROM movie;
```

- **Пояснення та інтерпретація результату:** запит демонструє роботу всіх базових агрегатних функцій (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) без групування по всій таблиці `movie`. Результатом є один зведений рядок із макрохарактеристиками каталогу (для 5 стрічок після ЛР3: мінімальна тривалість — 132 хв «Parasite», максимальна — 180 хв «Oppenheimer», діапазон років — 1999–2023).

---

#### Запит 2: Статистика списків перегляду за статусом (`GROUP BY`)

- **Мета запиту:** підрахувати кількість записів, унікальних користувачів та унікальних фільмів у розрізі кожного статусу перегляду (`WATCHED` та `WATCH_LATER`).
- **SQL-код:**

```sql
SELECT
    status,
    COUNT(*) AS records_count,
    COUNT(DISTINCT user_id) AS unique_users,
    COUNT(DISTINCT movie_id) AS unique_movies
FROM user_movie_status
GROUP BY status
ORDER BY records_count DESC;
```

- **Пояснення та інтерпретація результату:** речення `GROUP BY status` формує окремі групи для кожного допустимого значення статусу. Використання `COUNT(DISTINCT ...)` дозволяє додатково оцінити охоплення користувачів та унікальних фільмів у кожній категорії, а `ORDER BY records_count DESC` виводить найпопулярніший статус першим.

---

#### Запит 3: Фільми із високим середнім рейтингом (`GROUP BY` + `HAVING`)

- **Мета запиту:** визначити кінострічки, середній рейтинг яких становить не менше 9 балів, із відображенням кількості оцінок, середнього, мінімального та максимального балу.
- **SQL-код:**

```sql
SELECT
    m.title,
    COUNT(r.rating_id) AS ratings_count,
    ROUND(AVG(r.score), 2) AS avg_score,
    MIN(r.score) AS min_score,
    MAX(r.score) AS max_score
FROM movie m
JOIN rating r ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.score) >= 9
ORDER BY avg_score DESC, m.title;
```

- **Пояснення та інтерпретація результату:** таблиці `movie` та `rating` об'єднуються за `movie_id`, після чого рядки групуються по кожному фільму. Речення `HAVING AVG(r.score) >= 9` фільтрує вже агреговані групи (на відміну від `WHERE`, який фільтрує окремі рядки до групування), залишаючи лише високооцінені фільми («Inception», «Interstellar», «Oppenheimer» тощо).

---

#### Запит 4: Статистика продуктивності режисерів (багатотаблична агрегація + `GROUP BY` + `HAVING`)

- **Мета запиту:** знайти режисерів, які мають щонайменше 2 фільми в каталозі, та обчислити сумарну й середню тривалість їхніх робіт.
- **SQL-код:**

```sql
SELECT
    p.full_name AS director_name,
    COUNT(md.movie_id) AS movies_directed,
    SUM(m.duration_minutes) AS total_runtime_minutes,
    ROUND(AVG(m.duration_minutes), 1) AS avg_runtime_minutes
FROM person p
JOIN movie_director md ON p.person_id = md.person_id
JOIN movie m ON md.movie_id = m.movie_id
GROUP BY p.person_id, p.full_name
HAVING COUNT(md.movie_id) >= 2
ORDER BY movies_directed DESC, director_name;
```

- **Пояснення та інтерпретація результату:** запит об'єднує три таблиці (`person`, `movie_director`, `movie`) через зв'язок M:N, агрегує показники по кожному режисеру та відсіює тих, хто має менше 2 фільмів. У поточних даних умові відповідає Крістофер Нолан (`Christopher Nolan`), для якого підраховується загальний хронометраж його стрічок у базі.

---

### 2.2. Запити з різними типами `JOIN`

#### Запит 5: Фільми з їхніми жанрами та режисерами (`INNER JOIN`)

- **Мета запиту:** отримати зведену вітрину фільмів із зазначенням року виходу, назви жанру та імені режисера лише для тих стрічок, які мають прив'язані записи в обох зв'язуючих таблицях.
- **SQL-код:**

```sql
SELECT
    m.title,
    m.release_year,
    g.name AS genre_name,
    p.full_name AS director_name
FROM movie m
INNER JOIN movie_genre mg ON m.movie_id = mg.movie_id
INNER JOIN genre g ON mg.genre_id = g.genre_id
INNER JOIN movie_director md ON m.movie_id = md.movie_id
INNER JOIN person p ON md.person_id = p.person_id
ORDER BY m.release_year DESC, m.title, g.name;
```

- **Пояснення та інтерпретація результату:** `INNER JOIN` повертає лише ті рядки, для яких знайдено відповідність у всіх об'єднуваних таблицях. Якщо фільм має кілька жанрів (наприклад, «Inception» — `Sci-Fi` та `Action`), він з'являється окремим рядком для кожного жанру; фільми без призначеного жанру (наприклад, «Parasite» у базовому наборі даних) до вибірки не потрапляють.

---

#### Запит 6: Активність усіх користувачів щодо оцінювання (`LEFT JOIN`)

- **Мета запиту:** показати всіх зареєстрованих користувачів платформи, кількість виставлених ними оцінок та їхній середній бал, включно з користувачами без жодної оцінки.
- **SQL-код:**

```sql
SELECT
    u.username,
    u.email,
    COUNT(r.rating_id) AS ratings_given,
    ROUND(AVG(r.score), 2) AS avg_given_score
FROM "user" u
LEFT JOIN rating r ON u.user_id = r.user_id
GROUP BY u.user_id, u.username, u.email
ORDER BY ratings_given DESC, u.username;
```

- **Пояснення та інтерпретація результату:** `LEFT JOIN` зберігає всі рядки з лівої таблиці `"user"`, навіть якщо в таблиці `rating` немає відповідних записів. Завдяки використанню `COUNT(r.rating_id)` (а не `COUNT(*)`) для неактивних користувачів (зокрема `anna_movie`) коректно повертається `0` оцінок і `NULL` для середнього балу.

---

#### Запит 7: Усі жанри довідника та прив'язані до них фільми (`RIGHT JOIN`)

- **Мета запиту:** вивести повний перелік жанрів із таблиці `genre` разом із фільмами, що належать до кожного жанру, включно з порожніми жанрами без фільмів.
- **SQL-код:**

```sql
SELECT
    g.name AS genre_name,
    m.title AS movie_title,
    m.release_year
FROM movie m
INNER JOIN movie_genre mg ON m.movie_id = mg.movie_id
RIGHT JOIN genre g ON mg.genre_id = g.genre_id
ORDER BY g.name, m.title;
```

- **Пояснення та інтерпретація результату:** `RIGHT JOIN genre g` гарантує присутність у результаті кожного жанру з правої таблиці `genre`. Для жанру `Thriller`, до якого не прив'язано жодного фільму в `movie_genre`, стовпці `movie_title` і `release_year` приймають значення `NULL`, що дозволяє виявляти незаповнені категорії каталогу.

---

#### Запит 8: Зіставлення оцінок та статусів перегляду (`FULL OUTER JOIN`)

- **Мета запиту:** побудувати повну матрицю взаємодії користувачів із фільмами, об'єднавши таблиці `rating` та `user_movie_status` за парою `(user_id, movie_id)`.
- **SQL-код:**

```sql
SELECT
    u.username,
    m.title,
    r.score,
    s.status
FROM rating r
FULL OUTER JOIN user_movie_status s
    ON r.user_id = s.user_id AND r.movie_id = s.movie_id
INNER JOIN "user" u ON u.user_id = COALESCE(r.user_id, s.user_id)
INNER JOIN movie m ON m.movie_id = COALESCE(r.movie_id, s.movie_id)
ORDER BY u.username, m.title;
```

- **Пояснення та інтерпретація результату:** `FULL OUTER JOIN` поєднує обидві таблиці так, що у вибірку потрапляють три сценарії:
  1. Користувач і оцінив фільм, і додав статус перегляду (`score IS NOT NULL` та `status IS NOT NULL`).
  2. Користувач оцінив фільм без запису в списку перегляду (`status IS NULL`).
  3. Користувач додав фільм до списку (`WATCHED` / `WATCH_LATER`), але ще не оцінив його (`score IS NULL`).
  Функція `COALESCE` використовується для коректного підтягування імені користувача та назви фільму незалежно від того, з якої сторони `FULL OUTER JOIN` прийшов рядок.

---

### 2.3. Запити з підзапитами (`WHERE`, `SELECT`, `HAVING`)

#### Запит 9: Фільми, довші за середню тривалість каталогу (підзапит у `WHERE`)

- **Мета запиту:** відібрати стрічки, тривалість яких у хвилинах перевищує середнє значення тривалості всіх фільмів у базі.
- **SQL-код:**

```sql
SELECT
    title,
    release_year,
    duration_minutes
FROM movie
WHERE duration_minutes > (
    SELECT AVG(duration_minutes)
    FROM movie
)
ORDER BY duration_minutes DESC;
```

- **Пояснення та інтерпретація результату:** скалярний підзапит у `WHERE` обчислює середню тривалість по всій таблиці `movie` (одне числове значення), після чого зовнішній запит порівнює з ним кожен фільм. Це динамічний підхід: при додаванні нових стрічок поріг перераховується автоматично без жорсткого задання константи.

---

#### Запит 10: Порівняльна аналітика рейтингів фільмів із середнім по платформі (підзапити у `SELECT`)

- **Мета запиту:** для кожного фільму вивести кількість оцінок, його власний середній рейтинг і загальний середній рейтинг по всій платформі в одному результуючому наборі.
- **SQL-код:**

```sql
SELECT
    m.title,
    m.release_year,
    (
        SELECT COUNT(*)
        FROM rating r
        WHERE r.movie_id = m.movie_id
    ) AS ratings_count,
    (
        SELECT ROUND(AVG(r.score), 2)
        FROM rating r
        WHERE r.movie_id = m.movie_id
    ) AS movie_avg_score,
    (
        SELECT ROUND(AVG(score), 2)
        FROM rating
    ) AS platform_avg_score
FROM movie m
ORDER BY movie_avg_score DESC NULLS LAST, m.title;
```

- **Пояснення та інтерпретація результату:** перші два підзапити у `SELECT` є корельованими (посилаються на `m.movie_id` зовнішнього запиту) і обчислюють локальну статистику для кожного фільму, тоді як третій підзапит є незалежним скалярним підзапитом і повертає загальний бенчмарк платформи. `NULLS LAST` розміщує фільми без оцінок у кінці списку.

---

#### Запит 11: Найлояльніші користувачі (підзапит у `HAVING`)

- **Мета запиту:** визначити користувачів, чия середня виставлена оцінка є не нижчою за загальний середній бал по всій таблиці `rating`.
- **SQL-код:**

```sql
SELECT
    u.username,
    COUNT(r.rating_id) AS total_ratings,
    ROUND(AVG(r.score), 2) AS user_avg_score
FROM "user" u
JOIN rating r ON u.user_id = r.user_id
GROUP BY u.user_id, u.username
HAVING AVG(r.score) >= (
    SELECT AVG(score)
    FROM rating
)
ORDER BY user_avg_score DESC, u.username;
```

- **Пояснення та інтерпретація результату:** після групування оцінок по кожному користувачеві речення `HAVING` порівнює середній бал групи (`AVG(r.score)`) із глобальним середнім значенням оцінок, обчисленим у підзапиті. Це дозволяє виділити сегмент користувачів, які схильні ставити вищі за середні оцінки.

---

## 3. Висновки

У ході виконання лабораторної роботи №4 було розроблено та перевірено 11 аналітичних SQL-запитів (OLAP) для реляційної бази даних кіноплатформи у PostgreSQL:

1. **Агрегаційні запити (4 запити):** відпрацьовано функції `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, групування `GROUP BY`, фільтрацію агрегованих груп через `HAVING` та багатотабличну агрегацію.
2. **Операції `JOIN` (4 запити):** на практичних прикладах продемонстровано відмінності між `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN` та `FULL OUTER JOIN`, включно з обробкою `NULL`-значень та виявленням неповних зв'язків у даних.
3. **Підзапити (3 запити):** реалізовано скалярні та корельовані підзапити в реченнях `WHERE`, `SELECT` та `HAVING` для порівняльної аналітики відносно середніх показників по платформі.

Усі запити узгоджені зі схемою даних, виконуються без синтаксичних помилок у PostgreSQL (pgAdmin) і повертають коректні аналітичні результати.
