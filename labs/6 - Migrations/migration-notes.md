# Лабораторна робота 6: Міграції схеми за допомогою Prisma ORM

**Тема:** система бронювання квитків у кінотеатрі
**Виконали:** Даша (ініціалізація Prisma, базова міграція, нова таблиця), Ліза (зміна таблиці, видалення стовпця)
**Інструменти:** Prisma 6.19.3, PostgreSQL 16

## Порядок запуску

Потрібні Node.js 20+ і PostgreSQL з базою з лабораторної роботи 2 (виконані `01_schema.sql` і `02_seed.sql` з папки `labs/2 - DDL`).

```bash
cd "labs/6 - Migrations"
npm install                                    # Prisma 6.19.3 з package-lock.json
cp .env.example .env                           # за потреби змінити пароль у DATABASE_URL
npx prisma migrate resolve --applied 0_init    # базова міграція: схема вже існує
npx prisma migrate deploy                      # застосувати add_trailers, add_birth_date, drop_phone
npx prisma generate                            # згенерувати Prisma Client
node test.js                                   # перевірка нової таблиці trailers
npx prisma studio                              # перевірка таблиці customers
```

## Історія міграцій

| № | Міграція | Тип зміни | Що зроблено | Автор |
|---|---|---|---|---|
| 1 | `0_init` | базова | поточна схема з 10 таблиць зафіксована як початкова точка історії | Даша |
| 2 | `20261215140442_add_trailers` | нова таблиця | таблиця `trailers` зі зв'язком 1:N до `movies` | Даша |
| 3 | `20261215151950_add_birth_date_to_customers` | зміна таблиці | у `customers` додано стовпець `birth_date` | Ліза |
| 4 | `20261215153143_drop_phone_from_customers` | видалення стовпця | з `customers` видалено стовпець `phone` | Ліза |

Кожна зміна виконана окремою міграцією (`npx prisma migrate dev --name ...`), тому їх можна застосовувати по черзі. Усі міграції лежать у `prisma/migrations/`, кожна в окремій папці зі своїм `migration.sql`.

---

## 1. Ініціалізація Prisma

```bash
cd lab-6
npm init -y
npm install prisma@6 --save-dev
npm install @prisma/client@6
npx prisma init --datasource-provider postgresql
```

У файлі `.env` вказано підключення до бази з лабораторних 2-5:
```
DATABASE_URL="postgresql://postgres:password123@localhost:5432/cinema?schema=public"
```
Сам `.env` не потрапляє в git, у репозиторії лежить `.env.example` з тим самим рядком.

`prisma init` у Prisma 6.19 за замовчуванням налаштовує новий генератор `prisma-client`, який створює клієнт на TypeScript. Оскільки скрипт перевірки написаний на JavaScript, генератор замінено на класичний:

```prisma
generator client {
  provider = "prisma-client-js"
}
```

## 2. Аналіз існуючої схеми (`db pull`) і базова міграція `0_init`

```bash
npx prisma db pull
```

Prisma прочитала з бази всі 10 таблиць (`genres`, `movies`, `movie_genres`, `halls`, `seats`, `screenings`, `customers`, `bookings`, `tickets`, `payments`) і записала їх у `prisma/schema.prisma` як моделі разом із ключами, зв'язками і `ON DELETE CASCADE`. Обмеження `CHECK` Prisma в схемі не відображає (видає попередження), але в базі вони залишаються.

Оскільки таблиці вже існують, першою міграцією зроблено **базову** (baseline): вона описує поточну схему, але не виконується, а лише позначається як застосована. Інакше Prisma намагалась би створити таблиці повторно.

```bash
mkdir -p prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

Результат: `Migration 0_init marked as applied`. Prisma створила в базі службову таблицю `_prisma_migrations`, де веде історію застосованих міграцій.

---

## 3. Міграція `add-trailers`: нова таблиця

**Що змінилося:** додано таблицю `trailers` з трейлерами фільмів. Кожен трейлер належить одному фільму, у фільму може бути кілька трейлерів (зв'язок 1:N). При видаленні фільму його трейлери видаляються автоматично (`onDelete: Cascade`).

### `schema.prisma` до

Моделі `trailers` немає, у моделі `movies` немає зв'язку з трейлерами:

```prisma
model movies {
  movie_id     Int            @id @default(autoincrement())
  title        String         @db.VarChar(200)
  // ... інші поля без змін
  movie_genres movie_genres[]
  screenings   screenings[]
}
```

### `schema.prisma` після

Додано нову модель:

```prisma
model trailers {
  trailer_id   Int      @id @default(autoincrement())
  movie_id     Int
  url          String   @db.VarChar(300)
  duration_sec Int
  created_at   DateTime @default(now()) @db.Timestamp(6)
  movies       movies   @relation(fields: [movie_id], references: [movie_id], onDelete: Cascade)
}
```

У модель `movies` команда `npx prisma format` автоматично додала зворотний зв'язок:

```prisma
model movies {
  movie_id     Int            @id @default(autoincrement())
  title        String         @db.VarChar(200)
  // ... інші поля без змін
  movie_genres movie_genres[]
  screenings   screenings[]
  trailers     trailers[]
}
```

Поле `trailers trailers[]` існує лише в схемі Prisma (для запитів типу "фільм разом з трейлерами"), стовпця в таблиці `movies` воно не створює.

### Команда

```bash
npx prisma migrate dev --name add-trailers
```

Prisma порівняла схему з базою, згенерувала папку `prisma/migrations/20261215140442_add_trailers/` і застосувала міграцію.

### Згенерований SQL (`migration.sql`)

```sql
-- CreateTable
CREATE TABLE "trailers" (
    "trailer_id" SERIAL NOT NULL,
    "movie_id" INTEGER NOT NULL,
    "url" VARCHAR(300) NOT NULL,
    "duration_sec" INTEGER NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "trailers_pkey" PRIMARY KEY ("trailer_id")
);

-- AddForeignKey
ALTER TABLE "trailers" ADD CONSTRAINT "trailers_movie_id_fkey" FOREIGN KEY ("movie_id") REFERENCES "movies"("movie_id") ON DELETE CASCADE ON UPDATE CASCADE;
```

Відповідність схеми і SQL:

| Prisma | PostgreSQL |
|---|---|
| `Int @id @default(autoincrement())` | `SERIAL NOT NULL` + `PRIMARY KEY` |
| `String @db.VarChar(300)` | `VARCHAR(300) NOT NULL` |
| `DateTime @default(now()) @db.Timestamp(6)` | `TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP` |
| `@relation(..., onDelete: Cascade)` | `FOREIGN KEY ... ON DELETE CASCADE ON UPDATE CASCADE` |

---

## 4. Перевірка нової таблиці через Prisma Client

Скрипт [test.js](test.js):
1. знаходить фільм "Інтерстеллар" (`prisma.movies.findFirst`);
2. вставляє рядок у нову таблицю (`prisma.trailers.create`);
3. читає всі фільми разом з їхніми трейлерами (`prisma.movies.findMany` з `select: { trailers: ... }`).

```bash
npx prisma generate
node test.js
```

Вивід (фрагмент):

```json
[
  {
    "movie_id": 1,
    "title": "Інтерстеллар",
    "trailers": [
      {
        "trailer_id": 1,
        "url": "https://example.com/trailers/interstellar",
        "duration_sec": 150
      }
    ]
  },
  {
    "movie_id": 2,
    "title": "Початок",
    "trailers": []
  },
  ...
  {
    "movie_id": 5,
    "title": "Старий фільм",
    "trailers": []
  }
]
```

![Вивід test.js](screenshots/test_output.png)

Вставка в нову таблицю і читання через зв'язок працюють: у "Інтерстеллара" з'явився трейлер, у решти фільмів список трейлерів порожній.

---

## 5. Міграція `add-birth-date-to-customers`: зміна таблиці

**Назва міграції:** `add-birth-date-to-customers`

### Опис

До таблиці `customers` додано необов'язкову колонку `birth_date` для зберігання дат народження клієнтів.

### Зміни у схемі

До міграції:
```prisma
phone String? @db.VarChar(20)
```

Після міграції:
```prisma
phone      String?   @db.VarChar(20)
birth_date DateTime? @db.Date
```

### Згенерований SQL-код

```sql
-- AlterTable
ALTER TABLE "customers" ADD COLUMN     "birth_date" DATE;
```

## 6. Міграція `drop-phone-from-customers`: видалення стовпця

**Назва міграції:** `drop-phone-from-customers`

### Опис

З таблиці `customers` видалено колонку `phone`. Усі дані, які зберігалися в цій колонці, були втрачені внаслідок виконання міграції. Prisma попереджає про це прямо у файлі міграції:

```sql
/*
  Warnings:

  - You are about to drop the column `phone` on the `customers` table. All the data in the column will be lost.

*/
```

### Зміни у схемі

До міграції:
```prisma
phone      String?   @db.VarChar(20)
birth_date DateTime? @db.Date
```

Після міграції:
```prisma
birth_date DateTime? @db.Date
```

### Згенерований SQL-код

```sql
-- AlterTable
ALTER TABLE "customers" DROP COLUMN "phone";
```

## 7. Перевірка змін у `customers` через Prisma Studio

- Обидві міграції були успішно створені та застосовані до бази даних.
- Prisma Client було успішно згенеровано.
- Prisma Studio було запущено для перевірки таблиці `customers`.
- У таблиці відображається колонка `birth_date`.
- Колонка `phone` відсутня у таблиці.

### Скріншот

![Prisma Studio: таблиця customers](screenshots/studio_customers.png)

Скріншот демонструє таблицю `customers` у Prisma Studio: є колонка `birth_date`, колонки `phone` немає. Через Prisma Studio додано нового клієнта (`customer_id = 6`) з датою народження 2002-05-15, тобто вставка в змінену таблицю працює.

---

## 8. Підсумкова схема змінених моделей

```prisma
model customers {
  customer_id Int        @id @default(autoincrement())
  first_name  String     @db.VarChar(50)
  last_name   String     @db.VarChar(50)
  email       String     @unique @db.VarChar(100)
  birth_date  DateTime?  @db.Date
  created_at  DateTime   @default(now()) @db.Timestamp(6)
  bookings    bookings[]
}

model trailers {
  trailer_id   Int      @id @default(autoincrement())
  movie_id     Int
  url          String   @db.VarChar(300)
  duration_sec Int
  created_at   DateTime @default(now()) @db.Timestamp(6)
  movies       movies   @relation(fields: [movie_id], references: [movie_id], onDelete: Cascade)
}
```

Повна схема: [prisma/schema.prisma](prisma/schema.prisma).

## Висновок

За допомогою Prisma ORM існуючу базу даних підключено без перестворення таблиць: `prisma db pull` зчитав схему, а базова міграція `0_init` зафіксувала її як початок історії. Після цього схема розвивалась трьома окремими міграціями, що охоплюють усі потрібні типи змін: створення нової таблиці зі зв'язком, додавання стовпця і видалення стовпця. Для кожної міграції Prisma згенерувала SQL, а результат перевірено двома способами: скриптом на Prisma Client (`test.js`, вставка і читання зі зв'язком) і через Prisma Studio (вставка клієнта з новим полем).
