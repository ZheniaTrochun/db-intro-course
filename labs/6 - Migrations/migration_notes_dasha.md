# Лабораторна робота 6: опис міграцій (частина Даші)

Автор: Даша
Prisma: 6.19.3, база: PostgreSQL 16 (`cinema`, Docker)
Міграції: `prisma/migrations/0_init`, `prisma/migrations/20261215140442_add_trailers`
Скрипт перевірки: [test.js](test.js)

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

## 4. Перевірка через Prisma Client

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

## Підсумок

| Міграція | Тип зміни | Що зроблено |
|---|---|---|
| `0_init` | базова | поточна схема з 10 таблиць зафіксована як початкова точка історії |
| `20261215140442_add_trailers` | нова таблиця | таблиця `trailers` зі зв'язком 1:N до `movies` |

Міграції зміни і видалення стовпця (`add-birth-date-to-customers`, `drop-phone-from-customers`) описані в частині Лізи: [migration_notes_liza.md](migration_notes_liza.md).
