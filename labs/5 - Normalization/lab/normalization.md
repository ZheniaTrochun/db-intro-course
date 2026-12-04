# Лабораторна робота №5. Нормалізація бази даних

## Мета

Проаналізувати схему бібліотеки з лабораторної роботи №2, визначити функціональні залежності, надлишковість та аномалії, привести схему до 3НФ і прибрати повторювані значення.

## Завдання

- виявити надлишковість та аномалії вставки, оновлення та видалення;
- перелічити функціональні залежності;
- визначити нормальну форму початкової схеми;
- показати кроки нормалізації 1НФ → 2НФ → 3НФ;
- навести `alter table` для змінених таблиць і `create table` для фінальної схеми.

SQL-скрипт фінальної схеми з тестовими даними знаходиться у файлі `normalization.sql`.

---

## 1. Початкова схема

Схема з лабораторної роботи №2:

- **`authors`** (ключ `author_id`): first_name, last_name, middle_name.
- **`readers`** (ключ `reader_id`): first_name, last_name, middle_name, phone, email, registration_date, reader_status.
- **`books`** (ключ `book_id`): author_id (FK), title, genre, publication_year, pages, language, book_status.
- **`loans`** (ключ `loan_id`): reader_id (FK), book_id (FK), loan_status, loan_date, due_date, return_date.

Щоб показати всі етапи нормалізації, за початкову ненормалізовану схему взято журнал видач: одну таблицю, у якій бібліотекар записує всі дані про читача, книги та видачі. Схема з лабораторної роботи №2 є результатом декомпозиції цього журналу.

**Журнал (ненормалізована форма):**

`journal(reader_name, phone, email, registration_date, reader_status, books, authors, genres, languages, loan_dates, due_dates, return_dates, loan_statuses)`

Приклад записів журналу:

1. **Коваленко Олена Петрівна**, +380501112233
   - books: Кобзар; Hamlet
   - authors: Шевченко Т.Г.; Shakespeare W.
   - genres: Поезія; Драма
   - loan_dates: 2026-10-20; 2026-11-05
2. **Мельник Андрій Іванович**, +380672223344
   - books: Захар Беркут; Сад божественних пісень
   - authors: Франко І.Я.; Сковорода Г.С.
   - genres: Історична повість; Поезія
   - loan_dates: 2026-11-01; 2026-11-15

---

## 2. Функціональні залежності

Мінімальний набір ФЗ для всіх атрибутів журналу:

1. `reader_id → first_name, last_name, middle_name, phone, email, registration_date, reader_status`
2. `phone → reader_id`
3. `email → reader_id`
4. `book_id → author_id, title, genre, publication_year, pages, language, book_status`
5. `author_id → author_first_name, author_last_name, author_middle_name`
6. `reader_id, book_id, loan_date → due_date, return_date, loan_status`

---

## 3. Нормальна форма початкової схеми

Журнал не перебуває навіть у 1НФ:

- в одній клітинці зберігається кілька книг, авторів, жанрів і дат (повторювані групи);
- ПІБ читача та автора записано одним рядком, тобто атрибут не атомарний.

Аномалії журналу:

- **вставки:** не можна додати книгу чи автора, доки книгу хтось не візьме;
- **оновлення:** зміна телефону читача або назви жанру потребує правки в багатьох місцях;
- **видалення:** якщо видалити єдину видачу книги «Hamlet», зникнуть і дані про книгу та автора.

---

## 4. Нормалізація

### 1НФ

Кожна видача записується окремим рядком, ПІБ розбито на окремі стовпці, читач і книга отримують ідентифікатори.

`journal(reader_id, book_id, loan_date, first_name, last_name, middle_name, phone, email, registration_date, reader_status, title, author_id, author_first_name, author_last_name, author_middle_name, genre, publication_year, pages, language, book_status, due_date, return_date, loan_status)`

Первинний ключ: `(reader_id, book_id, loan_date)`.

Таблиця в 1НФ, але не в 2НФ: дані читача залежать лише від `reader_id` (ФЗ 1), а дані книги — лише від `book_id` (ФЗ 4), тобто від частини складеного ключа. Через це дані читача та книги повторюються в кожній видачі.

### 2НФ

Часткові залежності винесено в окремі таблиці:

- **`readers`** (ключ `reader_id`): first_name, last_name, middle_name, phone, email, registration_date, reader_status.
- **`books`** (ключ `book_id`): title, author_id, author_first_name, author_last_name, author_middle_name, genre, publication_year, pages, language, book_status.
- **`loans`** (ключ `(reader_id, book_id, loan_date)`): due_date, return_date, loan_status.

Таблиці в 2НФ, але `books` не в 3НФ: `book_id → author_id → author_first_name, ...` — транзитивна залежність (ФЗ 5). Ім'я автора повторюється для кожної його книги (у Франка дві книги).

### 3НФ

Транзитивну залежність винесено в таблицю `authors`. Для `loans` додано сурогатний ключ `loan_id`, щоб на видачу було простіше посилатися.

- **`authors`** (ключ `author_id`): first_name, last_name, middle_name.
- **`readers`** (ключ `reader_id`): first_name, last_name, middle_name, phone, email, registration_date, reader_status.
- **`books`** (ключ `book_id`): author_id (FK), title, genre, publication_year, pages, language, book_status.
- **`loans`** (ключ `loan_id`): reader_id (FK), book_id (FK), loan_status, loan_date, due_date, return_date.

Ця схема збігається зі схемою з лабораторної роботи №2 і перебуває в 3НФ: усі атрибути атомарні, ключі прості, а кожен неключовий атрибут залежить лише від первинного ключа.

### Довідники жанрів і мов

Формально `books` уже в 3НФ, але жанр і мова зберігаються як текст і повторюються: «Поезія» — у 4 книгах, «Українська» — у 5. Це дає ті самі аномалії:

- перейменування жанру потребує оновлення кількох рядків, а помилка в написанні створить «новий» жанр;
- не можна додати жанр, для якого ще немає книги;
- видалення єдиної книги жанру «Детектив» видаляє і сам жанр.

Тому жанри та мови винесено в таблиці-довідники `genres` і `languages`, а `books` посилається на них зовнішніми ключами.

---

## 5. Перероблений дизайн

- **`authors`**, **`readers`**, **`loans`** — без змін.
- **`genres`** — нова таблиця: `genre_id` (PK), `name` (`unique`).
- **`languages`** — нова таблиця: `language_id` (PK), `name` (`unique`).
- **`books`** — стовпці `genre` і `language` замінено на `genre_id` і `language_id` (FK).

Зміни до схеми з лабораторної роботи №2:

```sql
create table genres (
    genre_id integer generated always as identity primary key,
    name varchar(32) not null unique
);

create table languages (
    language_id integer generated always as identity primary key,
    name varchar(32) not null unique
);

insert into genres (name) select distinct genre from books where genre is not null;
insert into languages (name) select distinct language from books where language is not null;

alter table books
    add column genre_id integer references genres(genre_id),
    add column language_id integer references languages(language_id);

update books b set genre_id = g.genre_id from genres g where g.name = b.genre;
update books b set language_id = l.language_id from languages l where l.name = b.language;

alter table books
    drop column genre,
    drop column language;
```

Повний скрипт фінальної схеми з `drop table`, `create table` і тестовими даними — у файлі `normalization.sql`.

---

## 6. ER-діаграма після нормалізації

```mermaid
erDiagram
  AUTHOR ||--o{ BOOK : "пише"
  GENRE |o--o{ BOOK : "класифікує"
  LANGUAGE |o--o{ BOOK : "мова"
  READER ||--o{ LOAN : "оформлює"
  BOOK ||--o{ LOAN : "видається"

  AUTHOR {
    int author_id PK
    string first_name
    string last_name
    string middle_name
  }

  GENRE {
    int genre_id PK
    string name
  }

  LANGUAGE {
    int language_id PK
    string name
  }

  READER {
    int reader_id PK
    string first_name
    string last_name
    string middle_name
    string phone
    string email
    date registration_date
    string reader_status
  }

  BOOK {
    int book_id PK
    int author_id FK
    int genre_id FK
    int language_id FK
    string title
    int publication_year
    int pages
    string book_status
  }

  LOAN {
    int loan_id PK
    int reader_id FK
    int book_id FK
    string loan_status
    date loan_date
    date due_date
    date return_date
  }
```

---

## 7. Висновок

Журнал видач у ненормалізованій формі містив повторювані групи та призводив до аномалій вставки, оновлення та видалення. Розбиття на окремі рядки привело його до 1НФ, винесення даних читача та книги усунуло часткові залежності (2НФ), а винесення автора — транзитивну залежність (3НФ). Отримана схема збігається зі схемою з лабораторної роботи №2. Додатково жанри та мови винесено в довідники `genres` і `languages`, щоб кожне значення зберігалося лише один раз.
