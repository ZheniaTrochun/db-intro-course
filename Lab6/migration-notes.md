# Лабораторна робота 6: Міграції схем за допомогою Prisma ORM

**Репозиторій:** `db-intro-course`, гілка `Lab6`, папка `Lab6/`
**Стек:** PostgreSQL (Docker), Node.js 22, Prisma ORM 6.19.3
**База даних:** `lab6` (схема з лабораторної роботи 5, 10 таблиць)

## Вступ

Мета роботи: навчитися змінювати схему вже існуючої бази даних поступово, за допомогою міграцій Prisma, а не створюючи її заново. База з лабораторної роботи 5 (рецепти, інгредієнти, замовлення) спочатку зчитується в `schema.prisma` командою `prisma db pull`, після чого кожна зміна оформлюється окремою міграцією (`prisma migrate dev`). Кожна міграція зберігається в `prisma/migrations/` як SQL-файл і разом утворює історію змін схеми.

У роботі виконано три зміни, кожну окремою міграцією:

| № | Міграція | Тип зміни | Автор |
|---|---|---|---|
| 1 | `add_review_table` | нова таблиця | A |
| 2 | `add_category_description` | новий стовпець в існуючій таблиці | B |
| 3 | `drop_category_description` | видалення стовпця | B |

---

## 0. Початкова схема: `db pull` і baseline-міграція

### Підготовка

Створено окрему базу `lab6` і завантажено в неї схему з лабораторної роботи 5 (`Lab5/schema_normalized.sql`). Адреса підключення зберігається у файлі `.env`, який не потрапляє в Git (він у `.gitignore`).

### `prisma db pull`

Команда `npx prisma db pull` зчитала існуючі таблиці та записала їх як моделі у `prisma/schema.prisma`. Результат: **10 моделей**, що відповідають таблицям лабораторної роботи 5: `category`, `customer`, `ingredient`, `itemquantity`, `orders`, `recipe`, `recipeitemquantity`, `recipetaste`, `taste`, `unit`.

Prisma також повідомила, що не підтримує `CHECK`-обмеження (наприклад, `ingredient_price_check`). У самій базі вони залишаються, але в `schema.prisma` не описуються.

> Примітка: спочатку `db pull` було виконано на базі `postgres`, де були таблиці з інших робіт (20 моделей). Тому створено окрему чисту базу `lab6`.

### Baseline-міграція `0_init`

База вже існувала до початку роботи з Prisma, тому для неї створено початкову міграцію `0_init` і позначено як застосовану:

```
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

Без цього Prisma вважала б, що історія міграцій порожня, і запропонувала б скинути базу. Після цього `npx prisma migrate status` показує `Database schema is up to date!`.

---

## Міграція 1: `add_review_table` (нова таблиця)

**Папка:** `prisma/migrations/20261207110548_add_review_table/`

### Що змінено

Додано нову таблицю `review` (відгук клієнта про інгредієнт). Кожен відгук містить оцінку, необов'язковий коментар і дату створення та прив'язаний до одного інгредієнта й одного клієнта. Зв'язок «один до багатьох»: в інгредієнта і в клієнта може бути багато відгуків.

### Модель Prisma до

Моделі `review` не існувало.

### Модель Prisma після

```prisma
model review {
  reviewid     Int        @id @default(autoincrement())
  ingredientid Int
  customerid   Int
  rating       Int
  comment      String?
  createdate   DateTime   @default(now())
  ingredient   ingredient @relation(fields: [ingredientid], references: [ingredientid])
  customer     customer   @relation(fields: [customerid], references: [customerid])
}
```

У моделі `ingredient` і `customer` команда `npx prisma format` додала зворотні зв'язки:

```prisma
  reviews review[]
```

### Згенерований SQL

```sql
-- CreateTable
CREATE TABLE "review" (
    "reviewid" SERIAL NOT NULL,
    "ingredientid" INTEGER NOT NULL,
    "customerid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "createdate" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("reviewid")
);

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_ingredientid_fkey" FOREIGN KEY ("ingredientid") REFERENCES "ingredient"("ingredientid") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_customerid_fkey" FOREIGN KEY ("customerid") REFERENCES "customer"("customerid") ON DELETE RESTRICT ON UPDATE CASCADE;
```

Що важливо: `@id @default(autoincrement())` перетворилось на `SERIAL`, `String?` на `TEXT` без `NOT NULL`, а `@default(now())` на `DEFAULT CURRENT_TIMESTAMP`. Зв'язки стали зовнішніми ключами з `ON DELETE RESTRICT`: не можна видалити інгредієнт чи клієнта, поки в них є відгуки.

### Перевірка

Скрипт `test-review.js` (Prisma Client) читає інгредієнти разом із відгуками:

```javascript
const ingredients = await prisma.ingredient.findMany({
  include: { reviews: true },
});
```

Вивід скрипта (скорочено):

```json
[
  {
    "ingredientid": 1,
    "name": "Борошно Хуторок вищий сорт",
    "reviews": [
      { "reviewid": 1, "ingredientid": 1, "customerid": 1, "rating": 5,
        "comment": "awesome white powder", "createdate": "2026-12-07T11:37:11.554Z" }
    ]
  },
  {
    "ingredientid": 2,
    "name": "Цукор Повна Чаша білий кристалічний",
    "reviews": [
      { "reviewid": 2, "ingredientid": 2, "customerid": 2, "rating": 4,
        "comment": "Good sugar", "createdate": "2026-12-07T11:40:02.971Z" }
    ]
  },
  { "ingredientid": 3, "name": "Масло Яготинське 72%", "reviews": [] }
]
```

У борошна один відгук з оцінкою 5, у цукру один відгук з оцінкою 4, в інших інгредієнтів `reviews` порожній. Це підтверджує, що таблиця створена, а зв'язки працюють.

Таблиця `review` у Prisma Studio:

![Таблиця review у Prisma Studio](screenshots/photo_2026-12-07_13-50-21.jpg)

### Зауваження щодо Prisma Studio

Під час спроби додати запис через Prisma Studio (версія 0.511.0) виникла помилка `Unknown argument reviewid`. Studio передавало вручну введений ключ разом зі зв'язками (`connect`), що Prisma Client для автоінкрементного поля не дозволяє. Тому перший запис додано командою SQL через `psql`, а повну перевірку виконано через Prisma Client. Читання таблиць у Studio працює нормально.

---

## Міграція 2: `add_category_description` (новий стовпець)

**Папка:** `prisma/migrations/20261207191526_add_category_description/`

### Що змінено

До таблиці `category` додано необов'язковий стовпець `description`.

До:
```prisma
model category {
  categoryid Int    @id @default(autoincrement())
  name       String @db.VarChar(100)
  unitid     Int
  ...
}
```

Після:
```prisma
model category {
  categoryid  Int     @id @default(autoincrement())
  name        String  @db.VarChar(100)
  description String? @db.VarChar(255)
  unitid      Int
  ...
}
```

### Згенерований SQL

```sql
ALTER TABLE "category" ADD COLUMN "description" VARCHAR(255);
```

### Перевірка

Скрипт `test-category.js` створює категорію з описом і читає її разом із `unit`:

```json
[
  {
    "categoryid": 1,
    "name": "Борошно",
    "description": "Пшеничне борошно",
    "unitid": 1,
    "unit": { "unitid": 1, "unitname": "кг" }
  }
]
```

---

## Міграція 3: `drop_category_description` (видалення стовпця)

**Папка:** `prisma/migrations/20261207194528_drop_category_description/`

### Що змінено

З таблиці `category` видалено стовпець `description`. Prisma попередила, що дані стовпця буде втрачено.

До: модель `category` зі стовпцем `description` (див. «Після» в міграції 2).

Після:
```prisma
model category {
  categoryid Int    @id @default(autoincrement())
  name       String @db.VarChar(100)
  unitid     Int
  ...
}
```

### Згенерований SQL

```sql
/*
  Warnings:

  - You are about to drop the column `description` on the `category` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "category" DROP COLUMN "description";
```

### Перевірка

Структура таблиці після міграції (стовпця `description` більше немає):

![Структура таблиці category після видалення стовпця description](screenshots/Screenshot%202026-12-07%20225030.png)

---

## Повторний аналіз (`db pull`)

_(Вставити результат фінального `npx prisma db pull`: чи збігається `schema.prisma` з базою.)_

Команда `npx prisma migrate status` показує `Database schema is up to date!` (4 міграції: `0_init` та три міграції вище).

## Висновки

У роботі схема бази даних з лабораторної роботи 5 була підключена до Prisma ORM за допомогою `prisma db pull`, а потім змінена трьома окремими міграціями: додано нову таблицю `review` із зв'язками до `ingredient` і `customer`, додано стовпець `description` до `category` і потім видалено його. Кожна міграція збережена як SQL-файл у `prisma/migrations/`, тож повна історія змін схеми відтворюється в Git, а нова копія бази приводиться до актуального стану командою `prisma migrate dev`.

## Повторний аналіз (`db pull`)

Після всіх міграцій виконано `npx prisma db pull` для перевірки, що `schema.prisma` відповідає базі даних:

```prisma
npx prisma db pull

Loaded Prisma config from prisma.config.ts.

Prisma config detected, skipping environment variable loading.
Prisma schema loaded from prisma\schema.prisma
Datasource "db": PostgreSQL database "lab6", schema "public" at "localhost:5432"

✔ Introspected 11 models and wrote them into prisma\schema.prisma in 226ms

Run prisma generate to generate Prisma Client.
```

Prisma зчитала 11 моделей (10 таблиць із лабораторної роботи 5 і `review`). Схема в `schema.prisma` відповідає базі даних.

Під час роботи виявлено кілька практичних моментів: для вже існуючої бази потрібна baseline-міграція (`0_init`), інакше Prisma пропонує скинути дані; Prisma не описує `CHECK`-обмеження в `schema.prisma`, хоча вони залишаються в базі; Prisma Studio має обмеження при додаванні записів до таблиць з автоінкрементним ключем і зв'язками, тому для перевірки використано Prisma Client.
