# Лабораторна робота 6. Міграції схем за допомогою Prisma ORM

## Вступ

Мета роботи: розвинути схему вже існуючої бази даних PostgreSQL (інтернет-магазин з лабораторної 5) за допомогою міграцій Prisma ORM: підключитись до бази, зчитати схему, внести зміни окремими міграціями та перевірити результат за допомогою Prisma.

У нас своя локальна база PostgreSQL у Docker, а зміни схеми ми передавали одна одній через Git у вигляді міграцій.

Початкові таблиці: `customer`, `good`, `order`, `orderitem`, `payment`, `review`.

Підсумок змін: нова таблиця `promocode`; у `customer` додано поле `isActive`; поле `temp_status` додано й потім видалено.

---

## Крок 1. Ініціалізація Prisma

У папці проєкту `lab6-final` ми виконали команди:

```bash
npm init -y
npm install prisma --save-dev
npx prisma init --datasource-provider postgresql
```

Результат: файл `package.json`, папка `prisma/` з `schema.prisma`, файл `.env` і конфігураційний файл Prisma 7 (`prisma7.config.ts`). У ньому вказано шлях до схеми, папку міграцій і те, що адреса бази береться зі змінної `DATABASE_URL`:

```ts
export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: { path: "prisma/migrations" },
  datasource: { url: process.env["DATABASE_URL"] },
});
```

У `.env` рядок `DATABASE_URL` вказує на існуючу базу з лабораторної 5. Формат рядка:

```
DATABASE_URL="postgresql://USER:PASSWORD@localhost:PORT/DB_NAME?schema=public"
```

## Крок 2. Аналіз існуючої схеми

```bash
npx prisma db pull
```

Команда прочитала таблиці бази й записала їх як моделі в `prisma/schema.prisma` (шість моделей, по одній на таблицю). Окрім колонок Prisma додала поля зв'язків (`order order[]`, `review review[]` тощо). Модель `customer` одразу після зчитування:

```prisma
model customer {
  customerid        Int      @id @default(autoincrement())
  customerfirstname String   @db.VarChar(100)
  customerphone     String   @unique @db.VarChar(30)
  customeremail     String   @unique @db.VarChar(150)
  customerpassword  String   @db.VarChar(250)
  customerlastname  String   @default("") @db.VarChar(100)
  order             order[]
  review            review[]
}
```

Prisma попередила, що не переносить `CHECK`-обмеження таблиць `good`, `orderitem`, `payment` і `review` у файл схеми (коментар `/// This table contains check constraints...`). Самі обмеження в базі залишились.

## Крок 3. Baseline-міграція `0_init`

База вже містила таблиці, а історії міграцій Prisma ще не було. Перший `prisma migrate dev` у такій ситуації пропонує скинути базу з втратою даних. Тому поточну схему ми зафіксували як уже застосовану базову міграцію:

```bash
mkdir -p prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

Перша з цих команд створює папку, друга генерує SQL для переходу від порожньої бази до поточної схеми й записує його у файл, третя позначає міграцію як застосовану, не виконуючи її (таблиці вже існують). Нових таблиць ця міграція не створює.

`migrate diff` не генерує `CHECK`-обмеження, тому в `0_init` їх немає, хоча в самій базі вони є: `good_goodprice_check`, `good_goodquantity_check`, `good_goodstatus_check`, `orderitem_priceatpurchase_check`, `orderitem_quantity_check`, `payment_paymentmethod_check`, `payment_paymentprice_check`, `payment_paymentstatus_check`, `review_reviewgrade_check`. База, зібрана лише з міграцій, цих обмежень не матиме.

## Крок 4. Перші дві міграції

Кожну зміну схеми ми виконували окремою міграцією: спочатку редагується `schema.prisma`, потім запускається `npx prisma migrate dev --name <назва>`, яка створює папку `prisma/migrations/<мітка_часу>_<назва>/migration.sql` і застосовує її до бази.

### 4.1. `20261201212306_add_promocode_table` (нова таблиця)

Додано модель `promocode`: промокод із відсотком знижки, прапорцем чинності й датою створення. Зв'язків з іншими таблицями немає.

До: моделі `promocode` не було.

Після:

```prisma
model promocode {
  id        Int      @id @default(autoincrement())
  code      String   @unique
  discount  Float
  isValid   Boolean  @default(true)
  createdAt DateTime @default(now())
}
```

Команда:

```bash
npx prisma migrate dev --name add_promocode_table
```

SQL міграції:

```sql
-- CreateTable
CREATE TABLE "promocode" (
    "id" SERIAL NOT NULL,
    "code" TEXT NOT NULL,
    "discount" DOUBLE PRECISION NOT NULL,
    "isValid" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "promocode_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "promocode_code_key" ON "promocode"("code");
```

`@unique` на полі `code` Prisma перетворила на унікальний індекс.

### 4.2. `20261201212506_add_is_active_to_customer` (зміна існуючої таблиці)

У `customer` додано прапорець активності клієнта. Значення за замовчуванням `true`, тож існуючі рядки заповнились без ручного оновлення.

До:

```prisma
  customerlastname  String   @default("") @db.VarChar(100)
  order             order[]
```

Після:

```prisma
  customerlastname  String   @default("") @db.VarChar(100)
  isActive          Boolean  @default(true)
  order             order[]
```

Команда:

```bash
npx prisma migrate dev --name add_is_active_to_customer
```

SQL міграції:

```sql
-- AlterTable
ALTER TABLE "customer" ADD COLUMN     "isActive" BOOLEAN NOT NULL DEFAULT true;
```

## Крок 5. Розгортання другої копії бази

Щоб у кожної з нас була своя копія бази, другу копію розгорнули з дампу `backup_lab5.sql` у контейнері PostgreSQL з `docker-compose.yml` курсу (разом із pgAdmin):

```bash
cd ~/Desktop/labs/db-intro-course
docker compose up -d
docker compose exec -T postgres psql -U postgres -c "SELECT version();"
docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE lab6;"
docker compose exec -T postgres psql -U postgres -d lab6 < backup_lab5.sql
```

Дамп зроблено на PostgreSQL 18.6, а в цьому контейнері версія 17.5. Через це `psql` вивів повідомлення `invalid command \restrict` і `\unrestrict`: це службові рядки новішої версії `pg_dump`, на структуру й дані вони не вплинули.

Перевірка: `\dt` показав 7 таблиць (шість предметних і службову `_prisma_migrations`), а `SELECT count(*) FROM customer;` повернув 5. Базу `lab6` також переглянули в pgAdmin (`localhost:8080`).

## Крок 6. Підключення проєкту до другої бази

Проєкт із репозиторію підключили до другої копії бази:

```bash
git clone https://github.com/AriBlank/6labBD.git
cd 6labBD
npm install
echo 'DATABASE_URL="postgresql://postgres:password123@localhost:5432/lab6?schema=public"' > .env
npx prisma generate
```

`npm install` встановив Prisma 7.10.1, `.env` містить рядок підключення до `lab6`, а `prisma generate` створив клієнт у папці `generated/prisma` (у Prisma 7 його потрібно генерувати окремо).

**Виправлення baseline.** У дампі в таблиці `_prisma_migrations` запис про `0_init` мав контрольну суму порожнього файлу (`e3b0c442...`): коли міграцію позначали застосованою (крок 3), файл `migration.sql` був ще порожнім. Після того як у репозиторії з'явився повний SQL, суми розійшлися б, і Prisma запропонувала б скинути базу. Тому некоректний запис видалили, а міграцію позначили застосованою повторно (дані таблиць при цьому не змінюються):

```sql
DELETE FROM _prisma_migrations WHERE migration_name = '0_init';
```

```bash
npx prisma migrate resolve --applied 0_init
npx prisma migrate status
```

## Крок 7. Застосування міграцій на другій базі

Під час першого `npx prisma migrate dev` на другій базі Prisma застосувала дві міграції з кроку 4 у порядку міток часу, а вже потім створила нову (крок 8.1). Так схема й дані в обох базах прийшли до однакового стану.

## Крок 8. Ще дві міграції

### 8.1. `20261201215329_add_temp_column` (зміна існуючої таблиці)

У `customer` додано тимчасове необов'язкове текстове поле `temp_status`; воно потрібне, щоб наступною міграцією окремо показати видалення стовпця. Поле має тип `String?`, тому існуючі рядки отримали `NULL`.

До:

```prisma
  customerlastname  String   @default("") @db.VarChar(100)
  isActive          Boolean  @default(true)
  order             order[]
```

Після:

```prisma
  customerlastname  String   @default("") @db.VarChar(100)
  isActive          Boolean  @default(true)
  temp_status       String?
  order             order[]
```

Команда:

```bash
npx prisma migrate dev --name add_temp_column
```

SQL міграції:

```sql
-- AlterTable
ALTER TABLE "customer" ADD COLUMN     "temp_status" TEXT;
```

### 8.2. `20261201215524_remove_temp_column` (видалення стовпця)

З `customer` видалено поле `temp_status`. На нього не було зовнішніх ключів чи індексів.

До:

```prisma
  isActive          Boolean  @default(true)
  temp_status       String?
  order             order[]
```

Після:

```prisma
  isActive          Boolean  @default(true)
  order             order[]
```

Команда:

```bash
npx prisma migrate dev --name remove_temp_column
```

SQL міграції:

```sql
/*
  Warnings:

  - You are about to drop the column `temp_status` on the `customer` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "customer" DROP COLUMN "temp_status";
```

Prisma окремо попередила про втрату даних стовпця. У нашому випадку він був порожнім, але видалення стовпця незворотне, тож у реальній базі перед такою міграцією потрібна резервна копія.

### Хронологія міграцій

| Час (UTC) | Міграція | Перша локальна база (`lab_2`, порт 5433) | Друга локальна база (`lab6`, порт 5432) |
|---|---|---|---|
| 21:23 | `add_promocode_table` | створена й застосована | застосована командою `migrate dev` |
| 21:25 | `add_is_active_to_customer` | створена й застосована | застосована командою `migrate dev` |
| 21:53 | `add_temp_column` | застосована після `git pull` | створена й застосована |
| 21:55 | `remove_temp_column` | застосована після `git pull` | створена й застосована |

Конфліктів між міграціями не було: перед створенням нових ми кожного разу підтягували зміни одна одної, тому міграції додаються лише в хронологічному порядку.

## Крок 9. Підсумкові моделі

```prisma
model customer {
  customerid        Int      @id @default(autoincrement())
  customerfirstname String   @db.VarChar(100)
  customerphone     String   @unique @db.VarChar(30)
  customeremail     String   @unique @db.VarChar(150)
  customerpassword  String   @db.VarChar(250)
  customerlastname  String   @default("") @db.VarChar(100)
  isActive          Boolean  @default(true)
  order             order[]
  review            review[]
}

model promocode {
  id        Int      @id @default(autoincrement())
  code      String   @unique
  discount  Float
  isValid   Boolean  @default(true)
  createdAt DateTime @default(now())
}
```

## Крок 10. Фіксація в Git

Для подання в груповий репозиторій потрібні:

- `prisma/schema.prisma`;
- уся папка `prisma/migrations/` разом із `migration_lock.toml` (`0_init` і чотири міграції вище);
- `migration-notes.md`;
- папка `screenshots/` зі скріншотами Prisma Studio.

```bash
git status
git add prisma screenshots migration-notes.md
git commit -m "lab 6: prisma migrations, report, studio screenshots"
git push
```

В репозиторії всі файли відображаються коректно, посилання на останній [коміт](78c2f5809ddbd557b0d5933638ac371123f57d87)

## Крок 11. Перевірка через Prisma Studio

Для перевірки ми запустили Prisma Studio:

```bash
npx prisma studio
```

**Нова таблиця `promocode`.** Через кнопку Insert row додали промокод `WELCOME10` зі знижкою 10, а пізніше `New123` зі знижкою 20. Значення `isValid` (`true`) і `createdAt` Prisma підставила сама зі значень за замовчуванням, як описано в схемі (крок 4.1). Повторна спроба додати `WELCOME10` завершилась помилкою, бо поле `code` має унікальний індекс. Через це в `id` є пропуск: значення 2 використано невдалою вставкою, а наступний запис отримав 3.

![Таблиця promocode у Prisma Studio](screenshots/studio-promocode.png)

**Змінена таблиця `customer`.** Стовпець `isActive` є в усіх п'яти клієнтів зі значенням `true`: це значення за замовчуванням з міграції 4.2, яке отримали й уже існуючі рядки. Стовпця `temp_status` у таблиці немає, бо його видалено міграцією 8.2.

![Таблиця customer зі стовпцем isActive у Prisma Studio](screenshots/studio-customer.png)

**Статус міграцій:**

```bash
npx prisma migrate status
```

```text
Loaded Prisma config from prisma7.config.ts.

Prisma schema loaded from prisma/schema.prisma.
Datasource "db": PostgreSQL database "lab6", schema "public" at "localhost:5432"

5 migrations found in prisma/migrations

Database schema is up to date!
```

П'ять міграцій у папці: `0_init` і чотири міграції з цього звіту. Повідомлення про доступне оновлення Prisma до новішої версії в виводі пропущено, оновлення не виконувалось.