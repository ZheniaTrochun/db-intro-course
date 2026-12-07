# Лабораторна робота №6. Міграції схеми за допомогою Prisma ORM

## Мета

Підключити Prisma ORM до бази даних бібліотеки з лабораторної роботи №5, зчитати її схему в `schema.prisma` і поступово змінити схему за допомогою міграцій: додати нову таблицю, змінити існуючу та видалити стовпець.

## Завдання

- ініціалізувати Prisma та зчитати існуючу схему командою `prisma db pull`;
- додати нову таблицю;
- змінити існуючу таблицю (додати поле);
- видалити стовпець;
- для кожної зміни створити окрему міграцію;
- перевірити результат за допомогою Prisma Client і Prisma Studio.

Використано Prisma 6 (`prisma` і `@prisma/client` версії 6.19.3) та PostgreSQL 17.

---

## Файли

- `prisma/schema.prisma` — фінальна схема Prisma.
- `prisma/migrations/` — міграції, по одній папці на кожну зміну:
  - `0_init` — початкова схема з лабораторної роботи №5;
  - `1_add_reviews_table` — нова таблиця `reviews`;
  - `2_add_isbn_to_books` — нове поле `books.isbn`;
  - `3_drop_book_status` — видалення `books.book_status`.

  Prisma називає папки міграцій датою та часом створення, наприклад `20261204205645_add_reviews_table`. Для зручності їх перейменовано на `1_`, `2_`, `3_`: Prisma застосовує міграції в порядку назв папок, тому порядок не змінився. SQL у файлах міграцій записано з малих літер і без коментарів, на виконання це не впливає.
- `check.js` — скрипт перевірки на Prisma Client.
- `tests/` — скриншоти з Prisma Studio.
- `.env.example` — приклад рядка підключення до бази.

---

## Порядок запуску

1. Запустити PostgreSQL, наприклад `docker compose up -d` з кореня репозиторію (користувач `postgres`, пароль `password123`, порт 5432).
2. Створити базу `library` і виконати в ній [`normalization.sql`](https://github.com/vanyadzygman/db-intro-course/blob/Lab_5/labs/5%20-%20Normalization/lab/normalization.sql) з лабораторної роботи №5 (гілка `Lab_5`).
3. У папці лабораторної роботи скопіювати `.env.example` у `.env` і за потреби змінити `DATABASE_URL`.
4. Виконати команди:

```bash
npm install
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma generate
node check.js
```

- `migrate resolve --applied 0_init` позначає початкову міграцію як уже виконану, бо таблиці вже створено скриптом з лабораторної роботи №5.
- `migrate deploy` застосовує три міграції по черзі.
- `check.js` додає відгуки та ISBN і виводить результат (розділ 6).

Скрипт `check.js` при кожному запуску додає нові відгуки, тому його варто запускати один раз на свіжій базі.

---

## 1. Ініціалізація та аналіз існуючої схеми

```bash
npm init -y
npm install prisma@6 --save-dev
npm install @prisma/client@6
npx prisma init --datasource-provider postgresql
npx prisma db pull
```

`prisma db pull` зчитав з бази 6 моделей (`authors`, `readers`, `genres`, `languages`, `books`, `loans`) і 3 enum (`book_status`, `loan_status`, `reader_status`). Назви моделей і полів збігаються з назвами таблиць і стовпців у базі.

Модель `books` до змін:

```prisma
model books {
  book_id          Int         @id @default(autoincrement())
  author_id        Int
  genre_id         Int?
  language_id      Int?
  title            String      @db.VarChar(256)
  publication_year Int?        @db.SmallInt
  pages            Int
  book_status      book_status @default(available)
  authors          authors     @relation(fields: [author_id], references: [author_id], onDelete: NoAction, onUpdate: NoAction)
  genres           genres?     @relation(fields: [genre_id], references: [genre_id], onDelete: NoAction, onUpdate: NoAction)
  languages        languages?  @relation(fields: [language_id], references: [language_id], onDelete: NoAction, onUpdate: NoAction)
  loans            loans[]
}
```

Prisma не підтримує обмеження `check`, тому `books_pages_check`, `loans_check` і `loans_check1` не відображаються в `schema.prisma`, але залишаються в базі.

---

## 2. Початкова міграція `0_init`

База вже існує, тому `prisma migrate dev` без початкової міграції вважав би її розбіжною зі схемою й запропонував би її очистити. Щоб цього уникнути, поточну схему зафіксовано як початкову міграцію:

```bash
mkdir prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

Файл `0_init/migration.sql` описує всі таблиці з лабораторної роботи №5, а `migrate resolve` записує в таблицю `_prisma_migrations`, що ця міграція вже виконана.

---

## 3. Міграція `add_reviews_table` — нова таблиця

```bash
npx prisma migrate dev --name add-reviews-table
```

Додано таблицю `reviews` — відгуки читачів про книги з оцінкою. Кожен відгук пов'язаний з читачем і книгою, тому в `readers` і `books` додано зворотні зв'язки `reviews reviews[]`.

До: таблиці `reviews` немає.

Після:

```prisma
model reviews {
  review_id  Int      @id @default(autoincrement())
  reader_id  Int
  book_id    Int
  rating     Int      @db.SmallInt
  comment    String?
  created_at DateTime @default(now()) @db.Date
  readers    readers  @relation(fields: [reader_id], references: [reader_id])
  books      books    @relation(fields: [book_id], references: [book_id])
}
```

Згенерований SQL:

```sql
create table reviews (
    review_id serial not null,
    reader_id integer not null,
    book_id integer not null,
    rating smallint not null,
    comment text,
    created_at date not null default current_timestamp,

    constraint reviews_pkey primary key (review_id)
);

alter table reviews add constraint reviews_reader_id_fkey foreign key (reader_id) references readers(reader_id) on delete restrict on update cascade;

alter table reviews add constraint reviews_book_id_fkey foreign key (book_id) references books(book_id) on delete restrict on update cascade;
```

---

## 4. Міграція `add_isbn_to_books` — зміна існуючої таблиці

```bash
npx prisma migrate dev --name add-isbn-to-books
```

До моделі `books` додано необов'язкове поле `isbn` — міжнародний номер книги з 13 символів. Воно унікальне, бо дві різні книги не можуть мати однаковий ISBN. Поле необов'язкове, бо для наявних книг ISBN ще не відомий.

До:

```prisma
  title            String      @db.VarChar(256)
  publication_year Int?        @db.SmallInt
```

Після:

```prisma
  title            String      @db.VarChar(256)
  isbn             String?     @unique @db.VarChar(13)
  publication_year Int?        @db.SmallInt
```

Згенерований SQL:

```sql
alter table books add column isbn varchar(13);

create unique index books_isbn_key on books(isbn);
```

Перед застосуванням Prisma попереджає, що додавання `unique` не вдасться, якщо в стовпці вже є дублікати. Для нового порожнього стовпця це безпечно.

---

## 5. Міграція `drop_book_status` — видалення стовпця

```bash
npx prisma migrate dev --name drop-book-status
```

З моделі `books` видалено поле `book_status` і enum `book_status`. Стан книги дублював дані з таблиці `loans`: книга недоступна, якщо для неї є видача без `return_date`. У лабораторній роботі №3 після кожної видачі та повернення доводилося окремо оновлювати `book_status`, і якщо забути це зробити, дані в `books` і `loans` суперечили б одне одному. Тепер доступність книги визначається запитом до `loans`.

До:

```prisma
  pages            Int
  book_status      book_status @default(available)

enum book_status {
  available
  unavailable
}
```

Після:

```prisma
  pages            Int
```

Згенерований SQL:

```sql
alter table books drop column book_status;

drop type book_status;
```

Перед застосуванням Prisma попереджає про втрату даних у стовпці `book_status`.

---

## 6. Перевірка

Після міграцій `npx prisma migrate status` повертає `Database schema is up to date!`, а `npx prisma migrate diff --from-schema-datasource prisma/schema.prisma --to-schema-datamodel prisma/schema.prisma` не знаходить відмінностей між базою та `schema.prisma`.

Скрипт `check.js`:

- додає два відгуки до книги «Кобзар» (`book_id = 1`);
- записує ISBN для цієї книги;
- виводить книгу з відгуками та прізвищами читачів;
- пробує додати відгук до неіснуючої книги `book_id = 999`.

Вивід `node check.js`:

```
{
  "title": "Кобзар",
  "isbn": "9789660345461",
  "reviews": [
    {
      "rating": 5,
      "comment": "Улюблена збірка",
      "readers": {
        "last_name": "Коваленко"
      }
    },
    {
      "rating": 4,
      "comment": null,
      "readers": {
        "last_name": "Мельник"
      }
    }
  ]
}
Помилка: P2003
```

`P2003` — помилка Prisma про порушення зовнішнього ключа: відгук не можна додати до книги, якої немає.

Скриншоти з Prisma Studio (`npx prisma studio`):

- [`tests/studio_reviews.png`](tests/studio_reviews.png) — таблиця `reviews` з двома відгуками;
- [`tests/studio_books.png`](tests/studio_books.png) — таблиця `books`: є стовпець `isbn` (заповнений у «Кобзаря»), стовпця `book_status` немає.

---

## 7. Висновок

За допомогою Prisma ORM схему бази даних бібліотеки зчитано з PostgreSQL і змінено трьома окремими міграціями: додано таблицю відгуків `reviews`, поле `isbn` у `books` і видалено надлишковий стовпець `book_status`. Кожна міграція зберігається в окремій папці з SQL-файлом, тому історію змін схеми можна відтворити на іншій базі командою `prisma migrate deploy`. Перевірка через Prisma Client і Prisma Studio показала, що нові таблиці та поля працюють, а зовнішні ключі не дозволяють додати некоректні дані.
