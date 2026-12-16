# Лабораторна робота 4: Аналітичні SQL-запити (OLAP)

**Тема:** система бронювання квитків у кінотеатрі
**Виконали:** Ліза (запити з агрегацією), Даша (запити з JOIN і підзапитами)

**Файли:**
- [liza.sql](liza.sql), [queries_liza.md](queries_liza.md) - 4 запити з агрегатними функціями
- [dasha.sql](dasha.sql), [queries_dasha.md](queries_dasha.md), [dasha_output.txt](dasha_output.txt) - 3 запити з JOIN і 3 запити з підзапитами

Усі запити виконувались на базі, створеній `lab-2/01_schema.sql` і заповненій `lab-2/02_seed.sql`. Запити лише читаЫють дані.

| Вимога | Мінімум | Виконано |
|---|---|---|
| Запити з агрегацією (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`) | 4 | 4 (A1-A4) + агрегації в J2, J3, Q3 |
| Запити з різними типами `JOIN` | 3 | 3: `INNER`, `LEFT`, `CROSS` (J1-J3) |
| Запити з підзапитами | 3 | 3: у `WHERE`, `SELECT`, `HAVING` (Q1-Q3) |

---

## Порядок запуску

Перед запуском потрібна база даних з лабораторної роботи 2: у порожній базі PostgreSQL (pgAdmin -> Query Tool) виконати по черзі `01_schema.sql` і `02_seed.sql` з папки `labs/2 - DDL`.

Після цього виконати `liza.sql` і `dasha.sql` у будь-якому порядку. Усі запити лише читають дані (SELECT) і нічого не змінюють, тому їх можна запускати скільки завгодно разів. Результати, наведені у звіті, отримано на "свіжій" базі одразу після `02_seed.sql`.

## 1. Агрегатні запити (Ліза)

### A1. Виторг кінотеатру за місяцями

**Мета:** визначити загальний виторг кінотеатру за кожен місяць.

**Використані функції:** `SUM`, `GROUP BY`, `DATE_TRUNC`, `ORDER BY`.

**Опис:** запит обчислює суму всіх платежів за кожен місяць та сортує результати за датою.

**Очікуваний результат:** таблиця з місяцями та загальним виторгом за кожен місяць.

```sql
SELECT
    DATE_TRUNC('month', paid_at) AS month,
    SUM(amount) AS total_revenue
FROM payments
GROUP BY DATE_TRUNC('month', paid_at)
ORDER BY month;
```

**Результат:**

```
        month        | total_revenue 
---------------------+---------------
 2026-12-01 00:00:00 |        940.00
(1 row)
```

---

### A2. Клієнти, які придбали більше одного квитка

**Мета:** знайти клієнтів, які придбали більше одного квитка.

**Використані функції:** `COUNT`, `GROUP BY`, `HAVING`, `JOIN`.

**Опис:** запит об'єднує таблиці клієнтів, бронювань і квитків. Враховуються лише оплачені бронювання. За допомогою `HAVING` відбираються клієнти, які придбали більше одного квитка.

**Очікуваний результат:** список клієнтів із кількістю придбаних квитків.

```sql
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(t.ticket_id) AS tickets_purchased
FROM customers c
JOIN bookings b ON b.customer_id = c.customer_id
JOIN tickets t ON t.booking_id = b.booking_id
WHERE b.status = 'paid'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(t.ticket_id) > 1
ORDER BY tickets_purchased DESC;
```

**Результат:**

```
 customer_id | first_name | last_name | tickets_purchased 
-------------+------------+-----------+-------------------
           1 | Олена      | Коваленко |                 2
           2 | Андрій     | Шевченко  |                 2
           5 | Софія      | Ткаченко  |                 2
(3 rows)
```

---

### A3. Аналіз цін квитків за способами оплати

**Мета:** проаналізувати середню, мінімальну та максимальну ціну квитків залежно від способу оплати.

**Використані функції:** `AVG`, `MIN`, `MAX`, `GROUP BY`, `JOIN`.

**Опис:** запит об'єднує платежі, бронювання та квитки, після чого обчислює три показники ціни для кожного способу оплати.

**Очікуваний результат:** таблиця зі способами оплати та відповідними показниками цін квитків.

```sql
SELECT
    p.method AS payment_method,
    AVG(t.price) AS average_ticket_price,
    MIN(t.price) AS minimum_ticket_price,
    MAX(t.price) AS maximum_ticket_price
FROM payments p
JOIN bookings b ON b.booking_id = p.booking_id
JOIN tickets t ON t.booking_id = b.booking_id
GROUP BY p.method
ORDER BY p.method;
```

**Результат:**

```
 payment_method | average_ticket_price | minimum_ticket_price | maximum_ticket_price 
----------------+----------------------+----------------------+----------------------
 apple_pay      | 180.0000000000000000 |               180.00 |               180.00
 card           | 150.0000000000000000 |               150.00 |               150.00
 google_pay     | 140.0000000000000000 |               140.00 |               140.00
(3 rows)
```

---

### A4. Кількість бронювань за статусами

**Мета:** визначити кількість бронювань у кожному статусі.

**Використані функції:** `COUNT`, `GROUP BY`, `ORDER BY`.

**Опис:** запит групує бронювання за статусами та підраховує кількість записів у кожній групі.

**Очікуваний результат:** таблиця зі статусами бронювань та їх кількістю.

```sql
SELECT
    status,
    COUNT(booking_id) AS bookings_count
FROM bookings
GROUP BY status
ORDER BY status;
```

**Результат:**

```
  status   | bookings_count 
-----------+----------------
 cancelled |              1
 paid      |              3
 pending   |              1
(3 rows)
```

---

## 2. Запити з JOIN (Даша)

### J1. INNER JOIN: розклад сеансів

```sql
SELECT sc.screening_id,
       m.title       AS movie,
       h.name        AS hall,
       h.hall_type,
       sc.start_time,
       sc.base_price
FROM screenings sc
INNER JOIN movies m ON m.movie_id = sc.movie_id
INNER JOIN halls  h ON h.hall_id  = sc.hall_id
ORDER BY sc.start_time;
```

**Що робить:** об'єднує `screenings` з `movies` і `halls`, щоб замість номерів `movie_id` і `hall_id` показати назву фільму, назву і тип залу.

**Навіщо:** у таблиці сеансів зберігаються лише зовнішні ключі. Щоб отримати розклад, зрозумілий глядачу, потрібно підтягнути дані з батьківських таблиць. `INNER JOIN` повертає лише ті сеанси, для яких знайшлися і фільм, і зал (завдяки зовнішнім ключам це всі сеанси).

**Результат:** 5 сеансів, відсортованих за часом.

| screening_id | movie | hall | hall_type | start_time | base_price |
|---|---|---|---|---|---|
| 1 | Інтерстеллар | Зал 1 | standard | 2026-12-15 10:00 | 150.00 |
| 3 | 1+1 | Зал IMAX | imax | 2026-12-15 11:00 | 180.00 |
| 2 | Початок | Зал 1 | standard | 2026-12-15 14:00 | 160.00 |
| 4 | Таємниця Коко | Зал IMAX | imax | 2026-12-15 15:00 | 140.00 |
| 5 | Інтерстеллар | VIP-зал | vip | 2026-12-16 18:00 | 250.00 |

### J2. LEFT JOIN: кількість сеансів кожного фільму

```sql
-- включно з фільмами, у яких сеансів немає (для них 0)
SELECT m.title,
       COUNT(sc.screening_id) AS screenings_count
FROM movies m
LEFT JOIN screenings sc ON sc.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY screenings_count DESC, m.title;
```

**Що робить:** для кожного фільму рахує кількість сеансів (`COUNT` + `GROUP BY`).

**Навіщо:** `LEFT JOIN` залишає у результаті всі фільми, навіть ті, у яких немає жодного сеансу. З `INNER JOIN` такі фільми зникли б зі звіту. Рахуємо `COUNT(sc.screening_id)`, а не `COUNT(*)`, щоб для фільму без сеансів вийшов 0, а не 1.

**Результат:**

| title | screenings_count |
|---|---|
| Інтерстеллар | 2 |
| 1+1 | 1 |
| Початок | 1 |
| Таємниця Коко | 1 |
| Старий фільм | 0 |

"Старий фільм" знятий з прокату і сеансів не має, але завдяки `LEFT JOIN` він є у звіті з нулем.

### J3. CROSS JOIN: матриця "жанр x зал"

```sql
-- йде в кожному залі. CROSS JOIN дає всі комбінації жанрів і залів,
-- тому у звіті видно і нульові поєднання.
SELECT g.name AS genre,
       h.name AS hall,
       COUNT(sc.screening_id) AS screenings_count
FROM genres g
CROSS JOIN halls h
LEFT JOIN movie_genres mg ON mg.genre_id = g.genre_id
LEFT JOIN screenings  sc ON sc.movie_id = mg.movie_id
                        AND sc.hall_id  = h.hall_id
GROUP BY g.genre_id, g.name, h.hall_id, h.name
ORDER BY g.name, h.name;
```

**Що робить:** `CROSS JOIN` між `genres` і `halls` створює всі можливі пари "жанр + зал" (5 жанрів x 3 зали = 15 рядків). Далі через `LEFT JOIN` до `movie_genres` і `screenings` рахується, скільки сеансів кожного жанру йде в кожному залі.

**Навіщо:** адміністратору видно не тільки, де які жанри показуються, а й де їх немає зовсім (нулі). Без `CROSS JOIN` комбінації з нулем у звіт не потрапили б.

**Результат:** 15 рядків. Наприклад: фантастика найчастіше йде в Залі 1 (2 сеанси) і жодного разу в IMAX; комедії та анімація показуються лише в IMAX; у VIP-залі йдуть лише фантастика і пригоди (обидва жанри має "Інтерстеллар"). Один сеанс може рахуватися в кількох жанрах, якщо у фільму кілька жанрів.

---

## 3. Запити з підзапитами (Даша)

### Q1. Підзапит у WHERE: сеанси дорожчі за середню ціну

```sql
SELECT m.title,
       sc.start_time,
       sc.base_price,
       (SELECT ROUND(AVG(base_price), 2) FROM screenings) AS avg_price
FROM screenings sc
JOIN movies m ON m.movie_id = sc.movie_id
WHERE sc.base_price > (SELECT AVG(base_price) FROM screenings)
ORDER BY sc.base_price DESC;
```

**Що робить:** підзапит `(SELECT AVG(base_price) FROM screenings)` обчислює середню базову ціну, а зовнішній запит залишає лише сеанси з ціною вищою за неї. Той самий підзапит виведено окремим стовпцем, щоб було видно, з чим порівнюємо.

**Навіщо:** знайти "преміальні" сеанси без ручного підрахунку середнього: якщо ціни зміняться, запит автоматично використає нове середнє.

**Результат:** середня ціна 176.00, дорожчі за неї 2 сеанси:

| title | start_time | base_price | avg_price |
|---|---|---|---|
| Інтерстеллар | 2026-12-16 18:00 | 250.00 | 176.00 |
| 1+1 | 2026-12-15 11:00 | 180.00 | 176.00 |

### Q2. Підзапити в SELECT: статистика по залах

```sql
SELECT h.name AS hall,
       h.hall_type,
       (SELECT COUNT(*) FROM seats se WHERE se.hall_id = h.hall_id)       AS seats_count,
       (SELECT COUNT(*) FROM screenings sc WHERE sc.hall_id = h.hall_id)  AS screenings_count,
       (SELECT COUNT(*)
          FROM tickets t
          JOIN screenings sc ON sc.screening_id = t.screening_id
         WHERE sc.hall_id = h.hall_id)                                    AS tickets_sold
FROM halls h
ORDER BY h.hall_id;
```

**Що робить:** для кожного залу три корельовані підзапити в `SELECT` рахують кількість місць, кількість сеансів і кількість проданих квитків у цьому залі. "Корельований" означає, що підзапит виконується для кожного рядка зовнішнього запиту і використовує його значення `h.hall_id`.

**Навіщо:** отримати зведення по залах в одному запиті, не змішуючи три різні підрахунки в одному `GROUP BY` (що призвело б до множення рядків).

**Результат:**

| hall | hall_type | seats_count | screenings_count | tickets_sold |
|---|---|---|---|---|
| Зал 1 | standard | 15 | 2 | 3 |
| Зал IMAX | imax | 15 | 2 | 4 |
| VIP-зал | vip | 15 | 1 | 1 |

### Q3. Підзапит у HAVING: найпопулярніші жанри

```sql
SELECT g.name AS genre,
       COUNT(mg.movie_id) AS movies_count
FROM genres g
JOIN movie_genres mg ON mg.genre_id = g.genre_id
GROUP BY g.genre_id, g.name
HAVING COUNT(mg.movie_id) > (
    SELECT AVG(cnt)
    FROM (SELECT COUNT(*) AS cnt
          FROM movie_genres
          GROUP BY genre_id) AS per_genre
)
ORDER BY movies_count DESC, g.name;
```

**Що робить:** групує зв'язки фільм-жанр за жанром і рахує кількість фільмів у кожному. `HAVING` залишає лише жанри, у яких фільмів більше, ніж у середньому на жанр. Середнє обчислюється вкладеним підзапитом: спочатку кількість фільмів у кожному жанрі, потім `AVG` від цих чисел.

**Навіщо:** `WHERE` фільтрує окремі рядки до групування, а умову на результат агрегації (кількість фільмів у жанрі) можна перевірити лише в `HAVING`.

**Результат:** у середньому 1.8 фільму на жанр (9 зв'язків / 5 жанрів). Вище середнього:

| genre | movies_count |
|---|---|
| Драма | 3 |
| Пригоди | 2 |
| Фантастика | 2 |

---

## Висновок

Усі 10 запитів виконались без помилок і повернули очікувані результати. Агрегатні запити (`SUM`, `COUNT`, `AVG`, `MIN`, `MAX` з `GROUP BY` і `HAVING`) дають зведену статистику продажів: виторг за місяцями, активних клієнтів, ціни за способами оплати, розподіл бронювань за статусами. Запити з `INNER`, `LEFT` і `CROSS JOIN` об'єднують дані кількох таблиць, а підзапити у `WHERE`, `SELECT` і `HAVING` дозволяють порівнювати значення із середніми та будувати зведення без ручних обчислень.
