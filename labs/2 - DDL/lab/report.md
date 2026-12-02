# Лабораторна робота №2. Перетворення ER-діаграми на схему PostgreSQL

## Мета

Перетворити концептуальну ER-модель бібліотеки з лабораторної роботи №1 на реляційну схему в PostgreSQL: створити таблиці з первинними та зовнішніми ключами, налаштувати обмеження та заповнити таблиці тестовими даними.

## Завдання

- написати SQL DDL-інструкції для кожної таблиці з ER-діаграми;
- визначити типи даних, первинні та зовнішні ключі, обмеження `unique`, `not null`, `check`, `default`;
- вставити тестові дані (не менше 3–5 рядків у кожну таблицю);
- перевірити роботу схеми в pgAdmin.

SQL-скрипт з усіма операторами `create table` та `insert` знаходиться у файлі [`tables.sql`].

---

## 1. Перетворення ER-моделі на таблиці

Правила перетворення:

- кожна сутність стає таблицею (назви таблиць у множині, в нижньому регістрі);
- зв'язок many-to-many між читачами та книгами реалізовано таблицею `loans`, яка має власний первинний ключ `loan_id` і два зовнішні ключі;
- статуси читача, книги та видачі реалізовано типами `enum`.

| Сутність (ER) | Таблиця (PostgreSQL) |
| ------------- | -------------------- |
| Author        | `authors`            |
| Reader        | `readers`            |
| Book          | `books`              |
| Loan          | `loans`              |

Порядок створення таблиць: спочатку батьківські (`authors`, `readers`), потім дочірні (`books`, `loans`), щоб зовнішні ключі посилалися на вже існуючі таблиці.

---

## 2. Типи ENUM

| Тип             | Допустимі значення              | Використовується в      |
| --------------- | ------------------------------- | ----------------------- |
| `reader_status` | `active`, `inactive`            | `readers.reader_status` |
| `book_status`   | `available`, `unavailable`      | `books.book_status`     |
| `loan_status`   | `issued`, `returned`, `overdue` | `loans.loan_status`     |

---

## 3. Опис таблиць

Для первинних ключів використано `integer generated always as identity`: значення генерує сама база, починаючи з 1.

### Таблиця `authors`

| Стовпець    | Тип                | Ключ / обмеження |
| ----------- | ------------------ | ---------------- |
| author_id   | integer (identity) | primary key      |
| first_name  | varchar(32)        | not null         |
| last_name   | varchar(32)        | not null         |
| middle_name | varchar(32)        | необов'язковий   |

### Таблиця `readers`

| Стовпець          | Тип                | Ключ / обмеження               |
| ----------------- | ------------------ | ------------------------------ |
| reader_id         | integer (identity) | primary key                    |
| first_name        | varchar(32)        | not null                       |
| last_name         | varchar(32)        | not null                       |
| middle_name       | varchar(32)        | not null                       |
| phone             | varchar(32)        | not null, unique               |
| email             | varchar(64)        | not null, unique               |
| registration_date | date               | not null, default current_date |
| reader_status     | reader_status      | not null, default 'active'     |

### Таблиця `books`

| Стовпець         | Тип                | Ключ / обмеження                           |
| ---------------- | ------------------ | ------------------------------------------ |
| book_id          | integer (identity) | primary key                                |
| author_id        | integer            | not null, foreign key → authors(author_id) |
| title            | varchar(256)       | not null                                   |
| genre            | varchar(32)        | необов'язковий                             |
| publication_year | SMALLINT           | необов'язковий                             |
| pages            | integer            | not null, check (pages > 0)                |
| language         | varchar(32)        | необов'язковий                             |
| book_status      | book_status        | not null, default 'available'              |

### Таблиця `loans`

| Стовпець    | Тип                | Ключ / обмеження                                            |
| ----------- | ------------------ | ----------------------------------------------------------- |
| loan_id     | integer (identity) | primary key                                                 |
| reader_id   | integer            | not null, foreign key → readers(reader_id)                  |
| book_id     | integer            | not null, foreign key → books(book_id)                      |
| loan_status | loan_status        | not null, default 'issued'                                  |
| loan_date   | date               | not null, default current_date                              |
| due_date    | date               | not null, check (due_date ≥ loan_date)                      |
| return_date | date               | необов'язковий, check (return_date порожня або ≥ loan_date) |

---

## 4. Зв'язки (зовнішні ключі)

| Зовнішній ключ  | Посилається на    | Тип зв'язку |
| --------------- | ----------------- | ----------- |
| books.author_id | authors.author_id | one-to-many |
| loans.reader_id | readers.reader_id | one-to-many |
| loans.book_id   | books.book_id     | one-to-many |

---

## 5. Обмеження

- **primary key :** у кожній таблиці один первинний ключ.
- **foreign key:** `books.author_id`, `loans.reader_id`, `loans.book_id`.
- **unique:** `readers.phone`, `readers.email`.
- **not null:** усі обов'язкові поля, визначені в лабораторній роботі №1.
- **check:** `pages > 0`, `due_date >= loan_date`, `return_date >= loan_date`, якщо заповнена.
- **enum:** `reader_status`, `book_status`, `loan_status` приймають лише наведені вище значення.
- **default:** `registration_date` та `loan_date` дорівнюють поточній даті; `reader_status = 'active'`, `book_status = 'available'`, `loan_status = 'issued'`.

---

## 6. Припущення

- Кожна книга має одного автора.
- Кожен запис у таблиці `books` відповідає одній фізичній книзі, кількість примірників окремо не обліковується.
- Жанр і мова зберігаються як текст і не винесені в окремі таблиці.
- Поле `return_date` порожнє, доки книга на руках.
- Бізнес-правила, які потребують підрахунку інших рядків або перевірки значень в інших таблицях (не більше 5 книг на читача, неможливість видати недоступну книгу чи книгу неактивному читачу, строк 14 днів), у схемі не реалізовано. Їх буде перевірено в наступних лабораторних роботах.

---

## 7. Тестові дані

У кожну таблицю вставлено щонайменше 5 рядків. Спочатку заповнюються батьківські таблиці (`authors`, `readers`), потім `books`, потім `loans`, щоб зовнішні ключі посилалися на вже існуючі записи.

| Таблиця | Кількість рядків |
| ------- | ---------------- |
| authors | 7                |
| readers | 5                |
| books   | 8                |
| loans   | 6                |

---

## 8. Висновок

У ході лабораторної роботи №2 ER-модель бібліотеки перетворено на реляційну схему PostgreSQL з чотирьох таблиць: `authors`, `readers`, `books`, `loans`. Для кожної таблиці визначено типи даних, первинні ключі та обмеження `not null`, `UNIQUE`, `check`, `default`, а статуси задано типами `enum`. Зв'язки між сутностями реалізовано зовнішніми ключами, а зв'язок many-to-many між читачами та книгами реалізовано таблицею `loans`.

Таблиці заповнено тестовими даними, узгодженими зі схемою, та перевірено запитами `select`, зокрема запитом з'єднання кількох таблиць. Отримана схема є основою для лабораторних робіт з SQL-запитами, нормалізацією та міграціями.
