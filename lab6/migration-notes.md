# Лабораторна робота 6: міграції схем за допомогою Prisma ORM

**Тема:** система керування комп'ютерним клубом «NeoPlay»
**Виконали:** Пугач Владислав Олексійович, Пиріг Дмитро Генадійович
**Група:** ІМ-53

## Що зроблено

Ми підключили Prisma ORM до бази PostgreSQL з лабораторної 5 (нормалізована схема), прочитали її командою `prisma db pull` і зробили три міграції: додали нову таблицю, додали стовпець в існуючу таблицю і видалили стовпець. Потім перевірили результат скриптом з Prisma Client.

## Файли

- `prisma/schema.prisma`: схема після всіх змін.
- `prisma/migrations/`: папки міграцій з SQL (одна папка на міграцію) і файл `migration_lock.toml`.
- `test-client.js`: скрипт перевірки через Prisma Client.
- `prisma-client-output.png`: знімок екрана з результатом скрипта.
- `package.json`, `package-lock.json`: залежності проєкту.
- `.env`: адреса бази даних (тестова база з docker-compose курсу, паролі не особисті).

## 1. Налаштування

```
npm init -y
npm install prisma@6 --save-dev
npm install @prisma/client@6
npm install --save-dev dotenv
npx prisma init --datasource-provider postgresql
```

Команда `prisma init` створила у `prisma/schema.prisma` генератор нового типу (`prisma-client` з папкою `output`). Ми замінили його на звичайний `prisma-client-js` без `output`, щоб клієнт створювався в `node_modules` і працював із `require('@prisma/client')`:

```prisma
generator client {
  provider = "prisma-client-js"
}
```

У `.env` вказали адресу бази з docker-compose курсу:

```
DATABASE_URL="postgresql://postgres:password123@localhost:5432/postgres?schema=public"
```

Перед початком у базі була нормалізована схема з лабораторної 5 (`lab5/01_schema_3nf.sql` і `lab5/02_data_3nf.sql`).

## 2. Аналіз існуючої схеми

```
npx prisma db pull
```

Команда прочитала таблиці бази й записала їх у `prisma/schema.prisma` як моделі: `zone`, `client`, `computer`, `tariff`, `game`, `product`, `gaming_session`, `computer_game`, `session_product`. Складені первинні ключі стали `@@id([...])`, зовнішні ключі стали полями `@relation`.

Prisma не повністю підтримує обмеження `CHECK` і часткові унікальні індекси (`WHERE ended_at IS NULL`): у базі вони залишаються й працюють, але в `schema.prisma` описуються неповно або взагалі не описуються.

### Початкова міграція (baseline)

База вже існувала до Prisma, тому першу міграцію `0_init` створили з поточної схеми й позначили як уже застосовану. Це потрібно, щоб Prisma не пропонувала скинути базу:

```
mkdir -p prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

У створеному файлі `prisma/migrations/0_init/migration.sql` є всі 9 таблиць, первинні й зовнішні ключі та унікальні індекси, але немає обмежень `CHECK` і часткових індексів. У нашій базі вони залишаються, а якщо створити нову базу лише з міграцій, їх доведеться дописати вручну.

## 3. Міграція 1: нова таблиця `review`

**Що змінилося:** додали таблицю відгуків. Кожен сеанс може мати не більше одного відгуку (`session_id` унікальний), оцінка від 1 до 5 перевіряється в застосунку.

**Було:** таблиці `review` не існувало, а модель `gaming_session` закінчувалась полями зв'язків:

```prisma
model gaming_session {
  session_id            Int @id @default(autoincrement())
  // ... інші поля ...
  session_product       session_product[]
}
```

**Стало:** нова модель і зворотне поле в `gaming_session`:

```prisma
model review {
  review_id      Int            @id @default(autoincrement())
  session_id     Int            @unique
  rating         Int
  comment        String?
  created_at     DateTime       @default(now()) @db.Timestamp(6)
  gaming_session gaming_session @relation(fields: [session_id], references: [session_id], onDelete: Cascade)
}

model gaming_session {
  // ... ті самі поля ...
  session_product       session_product[]
  review                review?
}
```

**Команда:** `npx prisma migrate dev --name add-review-table`

Prisma замінює дефіси в назві на підкреслення, тому папка називається `<дата>_add_review_table`.

**Згенерований SQL** (`prisma/migrations/20261204165744_add_review_table/migration.sql`):

```sql
-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "session_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "review_session_id_key" ON "review"("session_id");

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "gaming_session"("session_id") ON DELETE CASCADE ON UPDATE CASCADE;
```

Якщо сеанс видалити, його відгук зникне разом з ним (`onDelete: Cascade`).

## 4. Міграція 2: новий стовпець `client.is_vip`

**Що змінилося:** до таблиці `client` додали булевий прапорець `is_vip` зі значенням за замовчуванням `false`. Існуючі клієнти отримують `false`.

**Було:**

```prisma
model client {
  client_id      Int              @id @default(autoincrement())
  last_name      String           @db.VarChar(50)
  first_name     String           @db.VarChar(50)
  middle_name    String?          @db.VarChar(50)
  phone          String           @unique @db.VarChar(20)
  email          String?          @unique @db.VarChar(100)
  birth_date     DateTime         @db.Date
  registered_at  DateTime         @default(dbgenerated("CURRENT_DATE")) @db.Date
  gaming_session gaming_session[]
}
```

**Стало:** додано один рядок після `registered_at`:

```prisma
  is_vip         Boolean          @default(false)
```

**Команда:** `npx prisma migrate dev --name add-client-is-vip`

**Згенерований SQL:**

```sql
-- AlterTable
ALTER TABLE "client" ADD COLUMN     "is_vip" BOOLEAN NOT NULL DEFAULT false;
```

## 5. Міграція 3: видалення стовпця `zone.description`

**Що змінилося:** з таблиці `zone` видалили стовпець `description`, бо опис зони ніде не використовується. Усі дані цього стовпця при цьому втрачаються, і Prisma попереджає про це перед застосуванням.

**Було:**

```prisma
model zone {
  zone_id     Int        @id @default(autoincrement())
  name        String     @unique @db.VarChar(50)
  description String?
  cpu         String     @db.VarChar(50)
  gpu         String     @db.VarChar(50)
  ram_gb      Int
  computer    computer[]
  tariff      tariff[]
}
```

**Стало:** рядок `description String?` видалено.

**Команда:** `npx prisma migrate dev --name drop-zone-description`

**Згенерований SQL:**

```sql
/*
  Warnings:

  - You are about to drop the column `description` on the `zone` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "zone" DROP COLUMN "description";
```

Перейменування стовпця Prisma розуміє як видалення і додавання нового (дані втрачаються), тому ми його не робили.

## 6. Перевірка через Prisma Client

Скрипт `test-client.js` запускали після застосування всіх міграцій:

```
node test-client.js
```

Що він робить:

1. Бере перший завершений сеанс і додає до нього відгук в нову таблицю `review` (оцінка 5).
2. Вибирає сеанси з відгуками разом з клієнтом, тобто перевіряє зв'язок `gaming_session` і `review`.
3. Встановлює `is_vip = true` для клієнта Коваленка і вибирає VIP-клієнтів, тобто перевіряє новий стовпець.
4. Вибирає зони без `description`, тобто перевіряє видалений стовпець.

Результат виконання:

![Результат test-client.js](prisma-client-output.png)

## 7. Підсумок

- Для кожної зміни зроблено окрему міграцію з зрозумілою назвою. Папка `prisma/migrations/` у Git показує історію схеми: `0_init`, `add_review_table`, `add_client_is_vip`, `drop_zone_description`.
- Обмеження `CHECK` (наприклад, оцінка відгуку від 1 до 5) і часткові індекси Prisma сама не створює. Для них у міграцію можна вручну дописати SQL (`prisma migrate dev --create-only`).

## Хто що робив

- **Пугач Владислав Олексійович:** налаштування Prisma, `db pull`, міграції (`prisma/`, `package.json`, `.env`).
- **Пиріг Дмитро Генадійович:** `test-client.js`, знімок результату і цей звіт (`migration-notes.md`).
