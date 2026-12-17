# Лабораторна робота 4. Аналітичні SQL-запити (OLAP)

Виконав: Козловський Ілля Олегович, група ІМ-54  
Тема: система прокату фільмів

## Файли та порядок запуску

Запускати в окремій порожній базі PostgreSQL. Спочатку `lab4_setup.sql`, решту файлів можна запускати в будь-якому порядку: вони лише читають дані.

| № | Файл | Що містить |
|---|---|---|
| 1 | `lab4_setup.sql` | Таблиці з лабораторної 2 і тестові дані |
| 2 | `lab4_aggregation.sql` | 4 запити з агрегацією, розділ 1 |
| 3 | `lab4_joins.sql` | 5 запитів із різними типами JOIN, розділ 2 |
| 4 | `lab4_subqueries.sql` | 5 запитів із підзапитами, розділ 3 |

Query Tool у pgAdmin показує результат лише останнього запиту, тому запити потрібно виділяти й запускати по одному. У файлах вони йдуть у тому ж порядку, що й тут.

## Дані

| Таблиця | Рядків |
|---|---|
| customer | 6 |
| film | 7 |
| genre | 6 |
| film_genre | 13 |
| copy | 9 |
| rental | 8 |
| payment | 7 |

## 1. Агрегація та групування

### 1.1. Загальна статистика оплат

**Що робить:** рахує кількість платежів, їхню суму, середнє, найменше й найбільше значення.

**Пояснення:** Показує загальний дохід прокату одним рядком. Усі п'ять агрегатних функцій працюють по всій таблиці, бо `GROUP BY` немає.

```sql
SELECT COUNT(*) AS payments,
       SUM(amount) AS total,
       ROUND(AVG(amount), 2) AS average,
       MIN(amount) AS smallest,
       MAX(amount) AS largest
FROM payment;
```

**Результат:**

| payments | total | average | smallest | largest |
|---|---|---|---|---|
| 7 | 640.00 | 91.43 | 60.00 | 150.00 |

### 1.2. Дохід за місяцями та типом оплати

**Що робить:** групує платежі за двома ознаками: місяць і тип.

**Пояснення:** Дає змогу порівняти місяці й побачити, яку частину доходу дають штрафи.

```sql
SELECT TO_CHAR(paid_at, 'YYYY-MM') AS month,
       type,
       COUNT(*) AS payments,
       SUM(amount) AS total
FROM payment
GROUP BY TO_CHAR(paid_at, 'YYYY-MM'), type
ORDER BY month, type;
```

**Результат:**

| month | type | payments | total |
|---|---|---|---|
| 2026-11 | прокат | 2 | 220.00 |
| 2026-12 | прокат | 4 | 330.00 |
| 2026-12 | штраф | 1 | 90.00 |

### 1.3. Жанри, у яких щонайменше 3 фільми

**Що робить:** рахує фільми та середню ціну в кожному жанрі й залишає лише великі жанри.

**Пояснення:** `HAVING` фільтрує вже готові групи. `WHERE` тут не підходить, бо виконується до групування.

```sql
SELECT g.name AS genre,
       COUNT(*) AS films,
       ROUND(AVG(f.daily_rate), 2) AS average_rate
FROM genre g
JOIN film_genre fg ON fg.genre_id = g.genre_id
JOIN film f ON f.film_id = fg.film_id
GROUP BY g.genre_id, g.name
HAVING COUNT(*) >= 3
ORDER BY films DESC;
```

**Результат:**

| genre | films | average_rate |
|---|---|---|
| Фантастика | 4 | 48.75 |
| Драма | 3 | 41.67 |

### 1.4. Скільки заплатив кожен клієнт

**Що робить:** об'єднує три таблиці й підсумовує оплати за клієнтом.

**Пояснення:** Показує найцінніших клієнтів. Клієнтів без жодної оплати у результаті немає, бо використано `INNER JOIN`.

```sql
SELECT c.customer_id,
       c.last_name,
       COUNT(*) AS payments,
       SUM(p.amount) AS total_paid
FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY c.customer_id, c.last_name
ORDER BY total_paid DESC, c.customer_id;
```

**Результат:**

| customer_id | last_name | payments | total_paid |
|---|---|---|---|
| 1 | Мельник | 3 | 220.00 |
| 2 | Коваль | 2 | 220.00 |
| 3 | Шевчук | 1 | 120.00 |
| 4 | Бондар | 1 | 80.00 |

## 2. Різні типи JOIN

### 2.1. INNER JOIN: історія прокатів

**Що робить:** виводить для кожного прокату клієнта, фільм та інвентарний номер диска.

**Пояснення:** Зводить дані з чотирьох таблиць. У результаті лише ті рядки, які мають пару в усіх таблицях.

```sql
SELECT r.rental_id, c.last_name, f.title, k.inventory_number, r.rented_at
FROM rental r
INNER JOIN customer c ON c.customer_id = r.customer_id
INNER JOIN copy k ON k.copy_id = r.copy_id
INNER JOIN film f ON f.film_id = k.film_id
ORDER BY r.rental_id;
```

**Результат:**

| rental_id | last_name | title | inventory_number | rented_at |
|---|---|---|---|---|
| 1 | Мельник | Матриця | INV-001 | 2026-11-20 14:00 |
| 2 | Коваль | Інтерстеллар | INV-004 | 2026-11-25 17:00 |
| 3 | Мельник | Шрек | INV-006 | 2026-12-01 13:00 |
| 4 | Шевчук | Титанік | INV-009 | 2026-12-05 16:00 |
| 5 | Бондар | Матриця | INV-001 | 2026-12-07 12:00 |
| 6 | Коваль | Тіні забутих предків | INV-008 | 2026-12-08 18:00 |
| 7 | Шевчук | Матриця | INV-002 | 2026-12-15 15:00 |
| 8 | Ткаченко | Початок | INV-003 | 2026-12-16 11:00 |

### 2.2. LEFT JOIN: кількість прокатів у кожного клієнта

**Що робить:** рахує прокати для всіх клієнтів, навіть якщо їх не було.

**Пояснення:** `LEFT JOIN` зберігає клієнта без прокатів (Кравченко). `COUNT(r.rental_id)` не враховує `NULL`, тому дає 0, а `COUNT(*)` дав би 1.

```sql
SELECT c.customer_id, c.last_name, COUNT(r.rental_id) AS rentals
FROM customer c
LEFT JOIN rental r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.last_name
ORDER BY rentals DESC, c.customer_id;
```

**Результат:**

| customer_id | last_name | rentals |
|---|---|---|
| 1 | Мельник | 2 |
| 2 | Коваль | 2 |
| 3 | Шевчук | 2 |
| 4 | Бондар | 1 |
| 5 | Ткаченко | 1 |
| 6 | Кравченко | 0 |

### 2.3. RIGHT JOIN: кількість копій кожного фільму

**Що робить:** рахує копії для всіх фільмів, зокрема тих, яких немає в наявності.

**Пояснення:** `RIGHT JOIN` зберігає всі рядки правої таблиці `film`, тому видно, що фільм «Дюна» не має копій.

```sql
SELECT f.film_id, f.title, COUNT(k.copy_id) AS copies
FROM copy k
RIGHT JOIN film f ON f.film_id = k.film_id
GROUP BY f.film_id, f.title
ORDER BY copies DESC, f.film_id;
```

**Результат:**

| film_id | title | copies |
|---|---|---|
| 1 | Матриця | 2 |
| 3 | Інтерстеллар | 2 |
| 4 | Шрек | 2 |
| 2 | Початок | 1 |
| 5 | Тіні забутих предків | 1 |
| 6 | Титанік | 1 |
| 7 | Дюна | 0 |

### 2.4. FULL JOIN: прокати фільмів у листопаді та грудні

**Що робить:** порівнює, скільки разів кожен фільм брали у двох місяцях.

**Пояснення:** `FULL JOIN` зберігає фільми, які брали лише в одному з місяців. `COALESCE` замінює порожнє значення на 0.

```sql
SELECT COALESCE(n.film_id, d.film_id) AS film_id,
       COALESCE(n.title, d.title) AS title,
       COALESCE(n.rentals, 0) AS november,
       COALESCE(d.rentals, 0) AS december
FROM (
    SELECT f.film_id, f.title, COUNT(*) AS rentals
    FROM rental r
    JOIN copy k ON k.copy_id = r.copy_id
    JOIN film f ON f.film_id = k.film_id
    WHERE r.rented_at >= '2026-11-01' AND r.rented_at < '2026-12-01'
    GROUP BY f.film_id, f.title
) n
FULL JOIN (
    SELECT f.film_id, f.title, COUNT(*) AS rentals
    FROM rental r
    JOIN copy k ON k.copy_id = r.copy_id
    JOIN film f ON f.film_id = k.film_id
    WHERE r.rented_at >= '2026-12-01' AND r.rented_at < '2027-01-01'
    GROUP BY f.film_id, f.title
) d ON d.film_id = n.film_id
ORDER BY film_id;
```

**Результат:**

| film_id | title | november | december |
|---|---|---|---|
| 1 | Матриця | 1 | 2 |
| 2 | Початок | 0 | 1 |
| 3 | Інтерстеллар | 1 | 0 |
| 4 | Шрек | 0 | 1 |
| 5 | Тіні забутих предків | 0 | 1 |
| 6 | Титанік | 0 | 1 |

### 2.5. CROSS JOIN: яких форматів бракує

**Що робить:** складає всі пари «фільм – формат» і залишає ті, для яких немає диска.

**Пояснення:** `CROSS JOIN` дає 7 × 2 = 14 пар. Після `LEFT JOIN` з копіями рядки з `NULL` показують, що варто докупити.

```sql
SELECT f.film_id, f.title, t.format AS missing_format
FROM film f
CROSS JOIN (VALUES ('DVD'::copy_format), ('Blu-ray'::copy_format)) AS t(format)
LEFT JOIN copy k ON k.film_id = f.film_id AND k.format = t.format
WHERE k.copy_id IS NULL
ORDER BY f.film_id, t.format;
```

**Результат:**

| film_id | title | missing_format |
|---|---|---|
| 2 | Початок | DVD |
| 4 | Шрек | Blu-ray |
| 5 | Тіні забутих предків | Blu-ray |
| 6 | Титанік | DVD |
| 7 | Дюна | DVD |
| 7 | Дюна | Blu-ray |

## 3. Підзапити

### 3.1. Підзапит у SELECT: ціна порівняно із середньою

**Що робить:** показує ціну кожного фільму, середню ціну та різницю між ними.

**Пояснення:** Підзапит повертає одне число, яке підставляється в кожен рядок. Окремі рядки при цьому не групуються.

```sql
SELECT film_id,
       title,
       daily_rate,
       ROUND((SELECT AVG(daily_rate) FROM film), 2) AS average_rate,
       ROUND(daily_rate - (SELECT AVG(daily_rate) FROM film), 2) AS difference
FROM film
ORDER BY difference DESC, film_id;
```

**Результат:**

| film_id | title | daily_rate | average_rate | difference |
|---|---|---|---|---|
| 7 | Дюна | 60.00 | 42.86 | 17.14 |
| 3 | Інтерстеллар | 50.00 | 42.86 | 7.14 |
| 2 | Початок | 45.00 | 42.86 | 2.14 |
| 1 | Матриця | 40.00 | 42.86 | -2.86 |
| 6 | Титанік | 40.00 | 42.86 | -2.86 |
| 5 | Тіні забутих предків | 35.00 | 42.86 | -7.86 |
| 4 | Шрек | 30.00 | 42.86 | -12.86 |

### 3.2. Підзапит у WHERE: платежі, більші за середній

**Що робить:** знаходить платежі, сума яких більша за середню.

**Пояснення:** Агрегатну функцію не можна писати прямо у `WHERE`, тому середнє рахує підзапит.

```sql
SELECT p.payment_id, c.last_name, p.amount, p.type
FROM payment p
JOIN rental r ON r.rental_id = p.rental_id
JOIN customer c ON c.customer_id = r.customer_id
WHERE p.amount > (SELECT AVG(amount) FROM payment)
ORDER BY p.amount DESC;
```

**Результат:**

| payment_id | last_name | amount | type |
|---|---|---|---|
| 2 | Коваль | 150.00 | прокат |
| 5 | Шевчук | 120.00 | прокат |

### 3.3. Підзапит у HAVING: клієнти, які заплатили більше за середнє

**Що робить:** порівнює суму оплат клієнта із середньою сумою на одного клієнта.

**Пояснення:** Внутрішній підзапит рахує суму для кожного клієнта, зовнішній бере їхнє середнє: (220 + 220 + 120 + 80) / 4 = 160. Враховано лише клієнтів, які вже платили.

```sql
SELECT c.customer_id, c.last_name, SUM(p.amount) AS total_paid
FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY c.customer_id, c.last_name
HAVING SUM(p.amount) > (
    SELECT AVG(t.customer_total)
    FROM (
        SELECT SUM(p2.amount) AS customer_total
        FROM rental r2
        JOIN payment p2 ON p2.rental_id = r2.rental_id
        GROUP BY r2.customer_id
    ) t
)
ORDER BY c.customer_id;
```

**Результат:**

| customer_id | last_name | total_paid |
|---|---|---|
| 1 | Мельник | 220.00 |
| 2 | Коваль | 220.00 |

### 3.4. Корельований підзапит: останній прокат кожного клієнта

**Що робить:** для кожного клієнта знаходить його найновіший прокат.

**Пояснення:** Підзапит посилається на клієнта із зовнішнього запиту, тому для кожного клієнта рахується своя найпізніша дата.

```sql
SELECT c.customer_id, c.last_name, f.title, r.rented_at
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN copy k ON k.copy_id = r.copy_id
JOIN film f ON f.film_id = k.film_id
WHERE r.rented_at = (
    SELECT MAX(r2.rented_at)
    FROM rental r2
    WHERE r2.customer_id = r.customer_id
)
ORDER BY c.customer_id;
```

**Результат:**

| customer_id | last_name | title | rented_at |
|---|---|---|---|
| 1 | Мельник | Шрек | 2026-12-01 13:00 |
| 2 | Коваль | Тіні забутих предків | 2026-12-08 18:00 |
| 3 | Шевчук | Матриця | 2026-12-15 15:00 |
| 4 | Бондар | Матриця | 2026-12-07 12:00 |
| 5 | Ткаченко | Початок | 2026-12-16 11:00 |

### 3.5. NOT EXISTS: фільми, які жодного разу не брали

**Що робить:** знаходить фільми без прокатів.

**Пояснення:** Допомагає побачити, що не приносить доходу. «Дюну» не брали, бо її копій ще немає.

```sql
SELECT f.film_id, f.title
FROM film f
WHERE NOT EXISTS (
    SELECT 1
    FROM copy k
    JOIN rental r ON r.copy_id = k.copy_id
    WHERE k.film_id = f.film_id
)
ORDER BY f.film_id;
```

**Результат:**

| film_id | title |
|---|---|
| 7 | Дюна |
