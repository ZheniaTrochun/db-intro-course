# Звіт до лабораторної роботи №4

**Бази даних · КПІ**

- **Виконав** Школа Михайло Володимирович, група ІМ-53.
- **Тема** — аналітичні SQL-запити (OLAP).
- **Мета** — застосувати агрегацію, `JOIN` і підзапити до даних бібліотеки та перевірити результати в PostgreSQL.

## Предметна область і схема

Бібліотека веде облік книг, авторів, читачів та історії видач. Один запис у `book` відповідає одній книзі для видачі. Кожна позика має дату видачі й планову дату повернення. Фактична дата з’являється, коли книгу повертають.

| Таблиця | Стовпці | Ключі |
| --- | --- | --- |
| `member` | `member_id`, `first_name`, `last_name`, `email`, `phone` | PK `member_id` |
| `author` | `author_id`, `first_name`, `last_name` | PK `author_id` |
| `book` | `book_id`, `title`, `isbn`, `publication_year` | PK `book_id` |
| `book_author` | `book_id`, `author_id` | Складений PK `(book_id, author_id)`. FK до `book` і `author` |
| `loan` | `loan_id`, `member_id`, `book_id`, `loan_date`, `due_date`, `return_date` | PK `loan_id`. FK `member_id` до `member`, FK `book_id` до `book` |

Ключі та рік видання мають тип `INTEGER`, дати — `DATE`, текстові поля — `VARCHAR` з довжинами зі схеми лабораторної №3. Читач і книга можуть мати по кілька позик. `book_author` забезпечує зв’язок M:N між книгами й авторами. `CHECK` контролюють формати полів, додатність року й порядок дат. Частковий унікальний індекс `loan_one_open_per_book` дозволяє для книги лише одну позику з `return_date IS NULL`.

`setup.sql` завантажує 5 читачів, 5 авторів, 5 книг, 6 записів авторства і 5 позик. `seed.sql` додає чотири завершені позики з ID 401–404. Усього після завантаження є 9 позик, із них 6 завершені. Початкові дані вже містять книгу без видач і читача без позик. Додаткові рядки дають різні тривалості, більше видач книги зі співавторами й грудень із поверненням без видач.

## Відповідність методичці

| Вимога | Запити |
| --- | --- |
| Щонайменше 4 запити з агрегаціями | Q1 `COUNT`, Q2 `SUM` і `AVG`, Q3 `GROUP BY`, `MIN` і `MAX`, Q4 `HAVING` |
| Щонайменше 3 типи з’єднань | Q5 `INNER JOIN`, Q6 `LEFT JOIN`, Q7 `FULL OUTER JOIN` |
| Щонайменше 3 підзапити | Q8 у `SELECT`, Q9 у `WHERE`, Q10 у `HAVING` |
| Багатотаблична агрегація та звіт | Q11 підсумки за авторами з 4 таблиць, Q12 рейтинг книг із показниками позик |
| SQL-скрипти й пояснення в Markdown | [queries.sql](queries.sql) і цей звіт |

Запити зібрано в одному файлі. Підготовку початкових даних, додаткові позики та перевірки винесено в окремі скрипти. [Методичка](https://github.com/ZheniaTrochun/db-intro-course/blob/master/labs/4%20-%20OLAP/lab_4.md) · [Лекція 5](https://github.com/ZheniaTrochun/db-intro-course/blob/master/lectures/05%20-%20JOINs%20and%20set%20operations/lecture_notes.md) · [Лекція 6](https://github.com/ZheniaTrochun/db-intro-course/blob/master/lectures/06%20-%20GROUP%20BY%20and%20window%20functions/lecture_notes.md)

## Запити та фактичні результати

Результати нижче отримано після `setup.sql` і `seed.sql`. У таблицях `NULL` позначає відсутнє значення, а місяць наведено датою його першого дня.

### Q1. Розмір каталогу

`COUNT(*)` рахує всі рядки `book`. Каталог містить 5 книг.

```sql
SELECT COUNT(*) AS total_books
FROM book;
```

| total_books |
| --- |
| 5 |

### Q2. Тривалість завершених позик

Різниця між двома датами дає кількість днів. Для шести завершених позик `SUM` дає 80 днів, а `AVG` із округленням — 13,33 дня.

```sql
SELECT SUM(l.return_date - l.loan_date) AS total_days,
       ROUND(AVG(l.return_date - l.loan_date), 2) AS avg_days
FROM loan AS l
WHERE l.return_date IS NOT NULL;
```

| total_days | avg_days |
| --- | --- |
| 80 | 13.33 |

### Q3. Місячна статистика видач

`GROUP BY` збирає видачі за місяцем. `MIN` і `MAX` показують першу та останню дати видачі, а `COUNT(*)` — кількість видач.

```sql
SELECT date_trunc('month', l.loan_date::timestamp)::date AS loan_month,
       COUNT(*) AS loan_count,
       MIN(l.loan_date) AS first_loan_date,
       MAX(l.loan_date) AS last_loan_date
FROM loan AS l
GROUP BY loan_month
ORDER BY loan_month;
```

| loan_month | loan_count | first_loan_date | last_loan_date |
| --- | --- | --- | --- |
| 2026-08-01 | 1 | 2026-08-25 | 2026-08-25 |
| 2026-09-01 | 4 | 2026-09-01 | 2026-09-21 |
| 2026-10-01 | 3 | 2026-10-01 | 2026-10-21 |
| 2026-11-01 | 1 | 2026-11-12 | 2026-11-12 |

### Q4. Місяці з двома чи більше видачами

`HAVING COUNT(*) >= 2` відбирає групи з Q3. У вересні було 4 видачі, у жовтні — 3. Серпень і листопад мають по одній видачі й не проходять умову.

```sql
SELECT date_trunc('month', l.loan_date::timestamp)::date AS loan_month,
       COUNT(*) AS loan_count,
       MIN(l.loan_date) AS first_loan_date,
       MAX(l.loan_date) AS last_loan_date
FROM loan AS l
GROUP BY loan_month
HAVING COUNT(*) >= 2
ORDER BY loan_month;
```

| loan_month | loan_count | first_loan_date | last_loan_date |
| --- | --- | --- | --- |
| 2026-09-01 | 4 | 2026-09-01 | 2026-09-21 |
| 2026-10-01 | 3 | 2026-10-01 | 2026-10-21 |

### Q5. Журнал видач із книгами й читачами

Два `INNER JOIN` додають назву книги та ім’я читача за зовнішніми ключами. Кожній із 9 позик відповідає один рядок журналу.

```sql
SELECT l.loan_id,
       b.title AS book_title,
       m.first_name || ' ' || m.last_name AS reader_name,
       l.loan_date,
       l.return_date
FROM loan AS l
INNER JOIN book AS b ON b.book_id = l.book_id
INNER JOIN member AS m ON m.member_id = l.member_id
ORDER BY l.loan_date, l.loan_id;
```

| loan_id | book_title | reader_name | loan_date | return_date |
| --- | --- | --- | --- | --- |
| 401 | Хіба ревуть воли, як ясла повні? | Андрій Мельник | 2026-08-25 | 2026-09-03 |
| 1 | Лісова пісня | Олена Коваль | 2026-09-01 | 2026-09-12 |
| 3 | Захар Беркут | Олена Коваль | 2026-09-02 | 2026-09-20 |
| 403 | Кобзар | Марія Бондар | 2026-09-10 | 2026-09-17 |
| 402 | Хіба ревуть воли, як ясла повні? | Андрій Мельник | 2026-09-21 | 2026-10-07 |
| 2 | Лісова пісня | Андрій Мельник | 2026-10-01 | NULL |
| 4 | Кобзар | Марія Бондар | 2026-10-20 | NULL |
| 5 | Хіба ревуть воли, як ясла повні? | Іван Шевченко | 2026-10-21 | NULL |
| 404 | Захар Беркут | Олена Коваль | 2026-11-12 | 2026-12-01 |

### Q6. Книги без історії видач

`LEFT JOIN` зберігає рядок книги, навіть коли для неї немає позик. Умова `l.loan_id IS NULL` залишає книгу «Борислав сміється».

```sql
SELECT b.book_id, b.title AS book_title
FROM book AS b
LEFT JOIN loan AS l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.book_id;
```

| book_id | book_title |
| --- | --- |
| 5 | Борислав сміється |

### Q7. Видачі й повернення за місяцями

Окремо підраховано видачі за `loan_date` та повернення за `return_date`. `FULL OUTER JOIN` зберігає серпень і листопад, де були лише видачі, та грудень, де було лише повернення. `COALESCE` підставляє нуль у відсутній місячний підсумок. Усього показано 9 видач і 6 повернень.

```sql
WITH monthly_issues AS (
    SELECT date_trunc('month', l.loan_date::timestamp)::date AS activity_month,
           COUNT(*) AS issued_count
    FROM loan AS l
    GROUP BY activity_month
), monthly_returns AS (
    SELECT date_trunc('month', l.return_date::timestamp)::date AS activity_month,
           COUNT(*) AS returned_count
    FROM loan AS l
    WHERE l.return_date IS NOT NULL
    GROUP BY activity_month
)
SELECT COALESCE(i.activity_month, r.activity_month) AS activity_month,
       COALESCE(i.issued_count, 0) AS issued_count,
       COALESCE(r.returned_count, 0) AS returned_count
FROM monthly_issues AS i
FULL OUTER JOIN monthly_returns AS r ON r.activity_month = i.activity_month
ORDER BY activity_month;
```

| activity_month | issued_count | returned_count |
| --- | --- | --- |
| 2026-08-01 | 1 | 0 |
| 2026-09-01 | 4 | 4 |
| 2026-10-01 | 3 | 1 |
| 2026-11-01 | 1 | 0 |
| 2026-12-01 | 0 | 1 |

### Q8. Кількість позик кожного читача

Підзапит у `SELECT` рахує позики за ID поточного читача. Найбільше позик мають Олена Коваль і Андрій Мельник, по три. У Софії Ткаченко — нуль позик.

```sql
SELECT m.member_id,
       m.first_name || ' ' || m.last_name AS reader_name,
       (SELECT COUNT(*) FROM loan AS l WHERE l.member_id = m.member_id) AS loan_count
FROM member AS m
ORDER BY loan_count DESC, m.member_id;
```

| member_id | reader_name | loan_count |
| --- | --- | --- |
| 1 | Олена Коваль | 3 |
| 2 | Андрій Мельник | 3 |
| 3 | Марія Бондар | 2 |
| 4 | Іван Шевченко | 1 |
| 5 | Софія Ткаченко | 0 |

### Q9. Завершені позики довші за середню

Підзапит у `WHERE` обчислює середню тривалість усіх завершених позик. Порівняння виконується з повним значенням середнього. У результаті три позики тривалістю 19, 18 і 16 днів.

```sql
SELECT l.loan_id, l.book_id, l.return_date - l.loan_date AS duration_days
FROM loan AS l
WHERE l.return_date IS NOT NULL
  AND l.return_date - l.loan_date > (
      SELECT AVG(completed.return_date - completed.loan_date)
      FROM loan AS completed
      WHERE completed.return_date IS NOT NULL
  )
ORDER BY duration_days DESC, l.loan_id;
```

| loan_id | book_id | duration_days |
| --- | --- | --- |
| 404 | 2 | 19 |
| 3 | 2 | 18 |
| 402 | 4 | 16 |

### Q10. Книги з кількістю видач вище середньої

Підзапит у `HAVING` рахує середнє число видач на книгу по всьому каталогу. До розрахунку входить книга з нулем видач, тому поріг дорівнює 9 ÷ 5 = 1,8. Вище цього порога чотири книги.

```sql
SELECT b.book_id, b.title AS book_title, COUNT(l.loan_id) AS loan_count
FROM book AS b
LEFT JOIN loan AS l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) > (
    SELECT AVG(catalog.loan_count)
    FROM (
        SELECT COUNT(all_loans.loan_id) AS loan_count
        FROM book AS all_books
        LEFT JOIN loan AS all_loans ON all_loans.book_id = all_books.book_id
        GROUP BY all_books.book_id
    ) AS catalog
)
ORDER BY loan_count DESC, b.book_id;
```

| book_id | book_title | loan_count |
| --- | --- | --- |
| 4 | Хіба ревуть воли, як ясла повні? | 3 |
| 1 | Лісова пісня | 2 |
| 2 | Захар Беркут | 2 |
| 3 | Кобзар | 2 |

### Q11. Книги та видачі за авторами

Чотири таблиці пов’язують автора з книгами та історією їхніх видач. `COUNT(DISTINCT b.book_id)` рахує кожну книгу автора один раз. Усі три видачі книги «Хіба ревуть воли, як ясла повні?» входять у підсумок кожного з двох співавторів. Підсумки за авторами описують попит на їхні книги й можуть містити спільні для кількох авторів позики.

```sql
SELECT a.author_id,
       a.first_name || ' ' || a.last_name AS author_name,
       COUNT(DISTINCT b.book_id) AS book_count,
       COUNT(l.loan_id) AS loan_count
FROM author AS a
LEFT JOIN book_author AS ba ON ba.author_id = a.author_id
LEFT JOIN book AS b ON b.book_id = ba.book_id
LEFT JOIN loan AS l ON l.book_id = b.book_id
GROUP BY a.author_id, a.first_name, a.last_name
ORDER BY loan_count DESC, a.author_id;
```

| author_id | author_name | book_count | loan_count |
| --- | --- | --- | --- |
| 4 | Панас Мирний | 1 | 3 |
| 5 | Іван Білик | 1 | 3 |
| 1 | Леся Українка | 1 | 2 |
| 2 | Іван Франко | 2 | 2 |
| 3 | Тарас Шевченко | 1 | 2 |

### Q12. Рейтинг книг зі станом позик

Показано кількість авторів і видач, відкриті позики, запізнілі повернення та середню тривалість завершених позик. Підзапит дає один рядок із кількістю авторів на книгу. Тому книга зі співавторами має 3 видачі й 2 авторів. Для книги без видач лічильники позик дорівнюють нулю, а середня тривалість — `NULL`.

```sql
SELECT b.book_id,
       b.title AS book_title,
       COALESCE(authors.author_count, 0) AS author_count,
       COUNT(l.loan_id) AS loan_count,
       COUNT(l.loan_id) FILTER (WHERE l.return_date IS NULL) AS open_count,
       COUNT(l.loan_id) FILTER (WHERE l.return_date > l.due_date) AS late_return_count,
       ROUND(AVG(l.return_date - l.loan_date), 2) AS avg_completed_days
FROM book AS b
LEFT JOIN (
    SELECT ba.book_id, COUNT(*) AS author_count
    FROM book_author AS ba
    GROUP BY ba.book_id
) AS authors ON authors.book_id = b.book_id
LEFT JOIN loan AS l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title, authors.author_count
ORDER BY loan_count DESC, b.book_id;
```

| book_id | book_title | author_count | loan_count | open_count | late_return_count | avg_completed_days |
| --- | --- | --- | --- | --- | --- | --- |
| 4 | Хіба ревуть воли, як ясла повні? | 2 | 3 | 1 | 1 | 12.50 |
| 1 | Лісова пісня | 1 | 2 | 1 | 0 | 11.00 |
| 2 | Захар Беркут | 1 | 2 | 0 | 2 | 18.50 |
| 3 | Кобзар | 1 | 2 | 1 | 0 | 7.00 |
| 5 | Борислав сміється | 1 | 0 | 0 | 0 | NULL |

## Фактичне тестування

Перевірку виконано 1 грудня 2026 року у PostgreSQL 18.6 через `psql` у новій базі `library_lab4` на ізольованому локальному кластері. Спочатку порівняно схему та всі рядки п’яти таблиць з окремою базою, створеною оригінальним `setup.sql` лабораторної №3. Схеми й дані збіглися. Q1–Q12 виконалися і на початковому наборі з 5 позиками, і після додавання 4 завершених позик. Після `seed.sql` початкові рядки також збіглися.

`tests.sql` виконав запити з `queries.sql` і звірив усі значення та порядок рядків. Результат **12 PASS, 0 FAIL**. Повний повторний запуск у другій порожній базі дав той самий результат. Окремо перевірено, що навмисна підміна `FULL OUTER JOIN` на `LEFT JOIN` у тимчасовій копії повертає `Q7 FAIL` і код завершення `3`. Команди відтворення наведено в [README.md](README.md).

## Висновок

На даних бібліотеки виконано 12 аналітичних запитів. Вони показали місяці найбільшої активності, найпопулярнішу книгу та тривалість завершених позик. Попереднє групування авторства в Q12 дало змогу порахувати видачі незалежно від кількості співавторів.
