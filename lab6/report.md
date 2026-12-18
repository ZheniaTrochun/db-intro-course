# Лабораторна робота №6: міграції схем за допомогою Prisma ORM

**Тема:** Інформаційна система кінотеатру (база даних `cinema_lab6`, 3NF)  
**Виконав:** Євмененко Дмитро Олександрович, група ІМ-51 
## Що зроблено

Підключено Prisma ORM до бази даних PostgreSQL `cinema_lab6` (нормалізована 3NF-схема з попередніх лабораторних робіт), виконано інтроспекцію схеми командою `npx prisma db pull --force`, зафіксовано базовий стан `0_init` і послідовно застосовано три міграції:

1. Додано нову таблицю `screening_review` зі зв'язком `1:1` до `ticket`.
2. Додано булеве поле `is_vip` у модель `client`.
3. Видалено поле `seattype` із моделі `seat`.

Результати перевірено скриптом `verify-prisma.js` через Prisma Client (`@prisma/client`).

## Файли проєкту

- `prisma/schema.prisma` — актуальна схема Prisma після всіх міграцій.
- `prisma/migrations/` — директорії міграцій із SQL-скриптами (`0_init`, `20261209000830_add_screening_review`, `20261209000938_add_client_is_vip`, `20261209001014_drop_seat_seattype`) і `migration_lock.toml`.
- `migration-notes.md` — звіт із описом міграцій, фрагментами «До / Після» та результатами перевірки.
- `verify-prisma.js` — скрипт перевірки операцій через Prisma Client.
- `verify-prisma.png` — знімок екрана з виводом виконання `node verify-prisma.js`.
- `prisma.config.ts`, `package.json`, `package-lock.json` — конфігурація та залежності проєкту.
- `.env`, `.gitignore` — параметри підключення до локальної бази `cinema_lab6` та правила ігнорування Git.

---

## 1. Налаштування середовища

У файлі `prisma.config.ts` налаштовано завантаження змінних середовища та шлях до схеми й міграцій:

```ts
import "dotenv/config";
import { defineConfig, env } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
  },
  datasource: {
    url: env("DATABASE_URL"),
  },
});
```

У `.env` задано рядок підключення до локальної бази даних `cinema_lab6`:

```env
DATABASE_URL="postgresql://postgres:12345@localhost:5432/cinema_lab6?schema=public"
```

Генератор клієнта в `prisma/schema.prisma` налаштовано на провайдер `prisma-client-js` без кастомного шляху виводу (`output`), щоб клієнт генерувався в `node_modules/@prisma/client` і підключався через `require('@prisma/client')`:

```prisma
generator client {
  provider = "prisma-client-js"
}
```

## 2. Аналіз існуючої схеми та базова міграція (0_init)

Інтроспекція бази даних `cinema_lab6` виконана командою:

```powershell
npx prisma db pull --force
```

Команда зчитала структуру бази та сформувала в `prisma/schema.prisma` 8 моделей 3NF:

- `ORDER`
- `client`
- `hall`
- `hall_type`
- `movie`
- `payment`
- `seat`
- `ticket`

Складені унікальні обмеження відображено через `@@unique([...])`, а зовнішні ключі — через `@relation(...)`.

Обмеження CHECK (зокрема для полів `hall.totalseats`, `movie.baseprice`, `movie.releaseyear`, `payment.amount`, `seat.rownumber`, `seat.seatnumber`) у Prisma Client не підтримуються повністю й виводяться як попередження під час інтроспекції, залишаючись у самій базі PostgreSQL.

Для фіксації початкового стану схеми створено базову міграцію `0_init`:

```powershell
New-Item -ItemType Directory -Force -Path "prisma\migrations\0_init" | Out-Null
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script -o prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

## 3. Міграція 1: нова таблиця screening_review

**Що змінилося:** додано нову модель `screening_review` для відгуків про сеанси зі зв'язком `1:1` до моделі `ticket` (`ticketid` має атрибут `@unique`). При видаленні квитка/сеансу пов'язаний відгук видаляється каскадно (`onDelete: Cascade`).

**До:**

```prisma
model ticket {
  ticketid Int      @id @default(autoincrement())
  orderid  Int
  movieid  Int
  seatid   Int
  showtime DateTime @db.Timestamp(6)
  movie    movie    @relation(fields: [movieid], references: [movieid], onDelete: NoAction, onUpdate: NoAction)
  ORDER    ORDER    @relation(fields: [orderid], references: [orderid], onDelete: NoAction, onUpdate: NoAction)
  seat     seat     @relation(fields: [seatid], references: [seatid], onDelete: NoAction, onUpdate: NoAction)

  @@unique([seatid, showtime], map: "uq_ticket_seat_showtime")
}
```

**Після:**

```prisma
model ticket {
  ticketid         Int               @id @default(autoincrement())
  orderid          Int
  movieid          Int
  seatid           Int
  showtime         DateTime          @db.Timestamp(6)
  movie            movie             @relation(fields: [movieid], references: [movieid], onDelete: NoAction, onUpdate: NoAction)
  ORDER            ORDER             @relation(fields: [orderid], references: [orderid], onDelete: NoAction, onUpdate: NoAction)
  seat             seat              @relation(fields: [seatid], references: [seatid], onDelete: NoAction, onUpdate: NoAction)
  screening_review screening_review?

  @@unique([seatid, showtime], map: "uq_ticket_seat_showtime")
}

model screening_review {
  review_id  Int      @id @default(autoincrement())
  ticketid   Int      @unique
  rating     Int
  comment    String?
  created_at DateTime @default(now()) @db.Timestamp(6)
  ticket     ticket   @relation(fields: [ticketid], references: [ticketid], onDelete: Cascade)
}
```

**Команда застосування міграції:**

```powershell
npx prisma migrate dev --name add-screening-review
```

**Згенерований SQL** (`prisma/migrations/20261209000830_add_screening_review/migration.sql`):

```sql
-- CreateTable
CREATE TABLE "screening_review" (
    "review_id" SERIAL NOT NULL,
    "ticketid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "screening_review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "screening_review_ticketid_key" ON "screening_review"("ticketid");

-- AddForeignKey
ALTER TABLE "screening_review" ADD CONSTRAINT "screening_review_ticketid_fkey" FOREIGN KEY ("ticketid") REFERENCES "ticket"("ticketid") ON DELETE CASCADE ON UPDATE CASCADE;
```

## 4. Міграція 2: нове поле client.is_vip

**Що змінилося:** до моделі `client` додано булеве поле `is_vip` зі значенням за замовчуванням `false`. Існуючі та нові клієнти за замовчуванням мають `is_vip = false`, а за потреби статус може оновлюватися через Prisma Client.

**До:**

```prisma
model client {
  clientid      Int      @id @default(autoincrement())
  last_name     String   @db.VarChar(50)
  first_name    String   @db.VarChar(50)
  middle_name   String?  @db.VarChar(50)
  email         String   @unique @db.VarChar(100)
  phone         String   @db.VarChar(20)
  registered_at DateTime @default(now()) @db.Timestamp(6)
  ORDER         ORDER[]
}
```

**Після:**

```prisma
model client {
  clientid      Int      @id @default(autoincrement())
  last_name     String   @db.VarChar(50)
  first_name    String   @db.VarChar(50)
  middle_name   String?  @db.VarChar(50)
  email         String   @unique @db.VarChar(100)
  phone         String   @db.VarChar(20)
  registered_at DateTime @default(now()) @db.Timestamp(6)
  is_vip        Boolean  @default(false)
  ORDER         ORDER[]
}
```

**Команда застосування міграції:**

```powershell
npx prisma migrate dev --name add-client-is-vip
```

**Згенерований SQL** (`prisma/migrations/20261209000938_add_client_is_vip/migration.sql`):

```sql
-- AlterTable
ALTER TABLE "client" ADD COLUMN "is_vip" BOOLEAN NOT NULL DEFAULT false;
```

## 5. Міграція 3: видалення поля seat.seattype

**Що змінилося:** із моделі `seat` видалено поле `seattype`, оскільки тип місця не використовується у поточній моделі даних. При виконанні міграції Prisma попереджає про втрату даних цього стовпця.

**До:**

```prisma
model seat {
  seatid     Int      @id @default(autoincrement())
  hallid     Int
  rownumber  Int
  seatnumber Int
  seattype   String   @default("Standard") @db.VarChar(50)
  hall       hall     @relation(fields: [hallid], references: [hallid], onDelete: NoAction, onUpdate: NoAction)
  ticket     ticket[]

  @@unique([hallid, rownumber, seatnumber], map: "uq_seat_hall_row_num")
}
```

**Після:**

```prisma
model seat {
  seatid     Int      @id @default(autoincrement())
  hallid     Int
  rownumber  Int
  seatnumber Int
  hall       hall     @relation(fields: [hallid], references: [hallid], onDelete: NoAction, onUpdate: NoAction)
  ticket     ticket[]

  @@unique([hallid, rownumber, seatnumber], map: "uq_seat_hall_row_num")
}
```

**Команда застосування міграції:**

```powershell
npx prisma migrate dev --name drop-seat-seattype
```

**Згенерований SQL** (`prisma/migrations/20261209001014_drop_seat_seattype/migration.sql`):

```sql
-- AlterTable
ALTER TABLE "seat" DROP COLUMN "seattype";
```

## 6. Перевірка через Prisma Client (verify-prisma.js)

Після застосування всіх міграцій і генерації клієнта (`npx prisma generate`) виконано скрипт:

```powershell
node verify-prisma.js
```

У скрипті `verify-prisma.js`:

1. Створюються/оновлюються тестові сутності кінотеатру (`client`, `hall_type`, `hall`, `seat`, `movie`, `ORDER`, `ticket`) у разі їх відсутності.
2. Виконується `prisma.screening_review.upsert(...)` для перевірки нової таблиці `screening_review` та зв'язку `1:1` із `ticket`.
3. Вибираються клієнти з `is_vip: true` разом із кількістю замовлень (`_count: { ORDER: true }`) для перевірки нового поля `client.is_vip`.
4. Виконується вибірка з `seat` разом із залом і типом залу (`hall -> hall_type`), щоб підтвердити актуальну структуру без поля `seattype`.

![Вивід verify-prisma.js](./verify-prisma.png)

## 7. Підсумок

- Кожна зміна схеми оформлена окремою міграцією в `prisma/migrations/`: `0_init`, `20261209000830_add_screening_review`, `20261209000938_add_client_is_vip`, `20261209001014_drop_seat_seattype`.
- Схема `prisma/schema.prisma`, SQL-міграції, скрипт перевірки `verify-prisma.js` та звіт `migration-notes.md` синхронізовані з поточним станом бази даних `cinema_lab6`.
- Додаткові обмеження CHECK за потреби можуть додаватися у SQL-файли міграцій (наприклад, через `npx prisma migrate dev --create-only`) або підтримуватися на рівні бази даних та застосунку.