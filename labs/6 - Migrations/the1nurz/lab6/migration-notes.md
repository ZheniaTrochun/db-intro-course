# Звіт про міграції схеми бібліотеки

**Лабораторна робота №6**

- **Студент** — Школа Михайло Володимирович
- **Група** — ІМ-53
- **GitHub** — `the1nurz`

Перевірено у Windows на PostgreSQL 18.6, Node.js 22.23.3, npm 10.9.9 та Prisma CLI / Client 6.19.3. Для `@prisma/config` через npm `overrides` зафіксовано виправлені `deepmerge-ts@8.0.0` і `effect@3.22.1`. Після встановлення `npm audit` повернула `found 0 vulnerabilities`. [Бюлетень deepmerge-ts](https://github.com/advisories/GHSA-ggr8-5vv4-36mx) · [Бюлетень Effect](https://github.com/advisories/GHSA-7589-6fvf-x4pw)

## 0. Початкова міграція `0_baseline`

`source.sql` завантажив вихідні дані у схему `lab5_source`. Після `schema.sql` і `normalize.sql` у `public` було п’ять нормалізованих таблиць і 30 рядків. `tests.sql` повернув `22 PASS, 0 FAIL`.

Фактичний запуск `npx prisma db pull --force` імпортував п’ять моделей. У PostgreSQL звірено PK для `member`, `author`, `book` і `loan`, складений PK `book_author(book_id, author_id)` і чотири зовнішні ключі. Для всіх чотирьох FK збережено `ON DELETE RESTRICT` (типова дія Prisma для обов’язкового зв’язку) і `ON UPDATE NO ACTION`. Поля з датами інтроспектовано як `DateTime @db.Date`, текстові поля мають рідні типи `@db.VarChar(n)`.

**До** — схема Prisma містила блоки `generator` і `datasource`. Під час відтворення baseline цільова БД була порожньою.

```prisma
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
```

**Після** — приклад інтроспектованої моделі зв’язку книг та авторів.

```prisma
model book_author {
  book_id   Int
  author_id Int
  author    author @relation(fields: [author_id], references: [author_id], onUpdate: NoAction)
  book      book   @relation(fields: [book_id], references: [book_id], onUpdate: NoAction)

  @@id([book_id, author_id])
}
```

У чернетці `prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script` були таблиці, PK і FK. Для baseline використано повний DDL із `schema.sql` №5, який також містить 11 обмежень `CHECK` і частковий унікальний індекс для однієї відкритої позики на книгу. [Документація Prisma про baseline](https://www.prisma.io/docs/orm/v6/prisma-migrate/workflows/baselining)

```sql
CONSTRAINT loan_due_date_check CHECK (due_date >= loan_date)
-- Фрагмент із визначення таблиці loan.

CREATE UNIQUE INDEX loan_one_open_per_book
    ON loan (book_id) WHERE return_date IS NULL;
```

У заповненій `library_lab6_upgrade` команда `npx prisma migrate resolve --applied 0_baseline` зареєструвала baseline. В окремій порожній `library_lab6_baseline` команда `migrate deploy` застосувала SQL міграції. Вивід `pg_dump --schema-only` для `public` був ідентичним вихідній схемі №5 після вилучення службової таблиці `_prisma_migrations` із порівняння. PostgreSQL 18.6 показав 11 `CHECK`, 4 FK, 15 `NOT NULL` і 5 PK. Після завантаження тестових даних усі 22 тести №5 повторно пройшли, зокрема для часткового унікального індексу та обмежень дат.

Prisma Client перевірив кількість рядків до й після завантаження зразка і прочитав позику разом із книгою та читачем.

```text
Baseline empty: {"member":0,"author":0,"book":0,"book_author":0,"loan":0}
Baseline seeded: {"member":5,"author":5,"book":5,"book_author":6,"loan":9}
Existing loan: {"loan_id":2,"due_date":"2026-10-15T00:00:00.000Z","book":{"title":"Лісова пісня"},"member":{"last_name":"Мельник"}}
```

## 1. Таблиця ISBN `20261212031307_add_book_isbn`

Бібліотечний запис книги може охоплювати видання з різними ISBN. Нова таблиця встановлює зв’язок «одна книга — багато ISBN». Складений PK забороняє повтор тієї самої пари, а FK перевіряє існування книги. Однакове значення ISBN у різних бібліотечних записах допускається, як і в схемі №5.

**До** — єдиний необов’язковий стовпець у `book`.

```prisma
isbn String? @db.VarChar(13)
```

**Після** — нова таблиця й обернене поле `book_isbn book_isbn[]` у моделі `book`.

```prisma
model book_isbn {
  book_id Int
  isbn    String @db.VarChar(13)
  book    book   @relation(fields: [book_id], references: [book_id], onDelete: Restrict, onUpdate: NoAction)

  @@id([book_id, isbn])
}
```

Переглянув чернетку `migrate dev --name add-book-isbn --create-only`. До згенерованих `CREATE TABLE` і `ADD FOREIGN KEY` додав у SQL обмеження `book_isbn_isbn_check` із правилом формату ISBN-10 / ISBN-13 із №5. Після окремого застосування `migrate dev` статус показав дві міграції.

У базовому зразку немає непорожніх ISBN. Перед прикладними міграціями додано три контрольні книги з ISBN-10 і ISBN-13, зокрема два бібліотечні записи з однаковим ISBN-13. Після створення таблиці Prisma Client вставив для книги №60001 два ідентифікатори. Один збігався з її старим ISBN, щоб перевірити обробку повтору під час остаточного перенесення. Негативні перевірки через Prisma Client також пройшли.

```text
ISBN relation: {"book_id":60001,"isbn":"9780306406157","book_isbn":[{"isbn":"0306406152"},{"isbn":"9780306406157"}]}
missing book: P2003
duplicate pair: P2002
invalid format: P2010, SQLSTATE 23514
```

## 2. Перейменування `20261212031609_rename_loan_due_date`

`planned_return_date` явно позначає заплановану дату, а `return_date` — фактичну. Чернетки другої й третьої прикладних міграцій згенерував командою `npx prisma migrate diff --from-schema-datasource prisma/schema.prisma --to-schema-datamodel prisma/schema.prisma --script`. Переглянутий SQL для перейменування пропонував видалити `due_date` і додати новий обов’язковий стовпець. У фінальному SQL використав перейменування з наявними даними й окремо оновив назву обмеження. Після окремого застосування `migrate dev` статус показав три міграції.

**До** — обов’язкова дата й перевірка порядку дат.

```sql
due_date DATE NOT NULL,
CONSTRAINT loan_due_date_check CHECK (due_date >= loan_date)
```

**Після** — застосовані команди.

```sql
ALTER TABLE "loan" RENAME COLUMN "due_date" TO "planned_return_date";
ALTER TABLE "loan" RENAME CONSTRAINT "loan_due_date_check" TO "loan_planned_return_date_check";
```

Prisma Client порівняв усі дев’ять планових дат з оригіналами в `lab5_source.loan`. Спроба задати планову дату раніше за дату видачі підтвердила дію перейменованого `CHECK`.

```text
All 9 planned return dates match Lab 5.
Loan 2: {"loan_id":2,"planned_return_date":"2026-10-15T00:00:00.000Z"}
Invalid planned date: SQLSTATE 23514
```

## 3. Видалення стовпця `20261212031657_remove_book_isbn_column`

Після додавання `book_isbn` стовпець `book.isbn` дублював спосіб зберігання ISBN. У чернетці Prisma був лише `DROP COLUMN`. Перед ним додав блокування `book` і копіювання непорожніх значень у межах тієї самої транзакції. `ON CONFLICT` залишає вже наявну тотожну пару й дозволяє зберегти інші ISBN. Після окремого застосування `migrate dev` статус показав чотири міграції.

**До** — ISBN міг залишатися у старому стовпці.

```sql
SELECT book_id, isbn FROM book WHERE isbn IS NOT NULL;
```

**Після** — усі значення зберігаються в `book_isbn`.

```sql
INSERT INTO "book_isbn" ("book_id", "isbn")
SELECT "book_id", "isbn" FROM "book"
WHERE "isbn" IS NOT NULL
ON CONFLICT ("book_id", "isbn") DO NOTHING;

ALTER TABLE "book" DROP COLUMN "isbn";
```

Prisma Client порівняв 30 оригінальних рядків із `lab5_source` після зміни назв і структури. Він також підтвердив перенесення трьох старих непорожніх ISBN та збереження додаткового ISBN, вставленого в нову таблицю на першому кроці.

```text
Lab 5 rows preserved: {"member":5,"author":5,"book":5,"book_author":6,"loan":9}
ISBN after backfill: [{"book_id":60001,"isbn":"0306406152"},{"book_id":60001,"isbn":"9780306406157"},{"book_id":60002,"isbn":"9780306406157"},{"book_id":60003,"isbn":"0306406152"}]
Legacy book.isbn exists: false
```

## Підсумковий запуск

- **Оновлення.** У `library_lab6_upgrade` baseline позначено як застосовану, три SQL-міграції застосовано по одній. Збережено всі 30 рядків зразка, всі дев’ять планових дат і контрольні ISBN.
- **Порожня база.** У `library_lab6_fresh` було нуль таблиць у `public`. `migrate deploy` застосував усі чотири міграції. Prisma Client до запуску демо повернув нуль рядків у всіх шести моделях.
- **Схема.** Для обох баз `prisma validate` підтвердила валідність схеми, а `prisma migrate status` підтвердила всі чотири міграції. Фінальні DDL із `pg_dump --schema-only` збіглися без `_prisma_migrations`. `prisma migrate diff` повернула `No difference detected.`; повторний `db pull --print` показав шість моделей.

Фрагмент підсумкової перевірки в обох базах.

```text
The schema at prisma\schema.prisma is valid 🚀
4 migrations found in prisma/migrations
Database schema is up to date!
```

Вивід `npm run demo` в обох базах.

```json
{
  "book_id": -600,
  "isbn": "9780000000002",
  "book": {
    "book_id": -600,
    "title": "Демонстраційна книга"
  }
}
```

Повторний запуск у базі, розгорнутій з нуля, зберіг по одному рядку в `book` і `book_isbn`. Команди для відтворення наведено в [README.md](README.md).
