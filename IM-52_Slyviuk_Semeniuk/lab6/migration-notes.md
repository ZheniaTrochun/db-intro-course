# Лабораторна робота 6: Міграції схем за допомогою Prisma ORM

**Виконали:** Слив'юк Вікторія, Семенюк Ліліана (ІМ-52)
**Предметна область:** мережа фітнес-клубів (схема в 3НФ з ЛР5)

## 1. Структура проєкту

| Файл / папка | Що містить | Хто |
|---|---|---|
| `package.json`, `package-lock.json` | залежності `prisma@6`, `@prisma/client@6` | Слив'юк Вікторія |
| `.env.example` | шаблон `DATABASE_URL` (сам `.env` у `.gitignore`) | Слив'юк Вікторія |
| `prisma/schema.prisma` | моделі Prisma, що відповідають таблицям бази | обидві |
| `prisma/migrations/` | по одній папці з `migration.sql` на кожну міграцію | обидві |
| `test.js` | перевірка змін через Prisma Client | Семенюк Ліліана |
| `screenshots/` | результати виконання | обидві |

## 2. Як запустити

1. Створити базу зі схемою ЛР5 (скрипти `03_schema_3nf_part1.sql`, `04_schema_3nf_part2.sql`).
2. Скопіювати `.env.example` у `.env` і вказати свої дані підключення.
3. Виконати:
   ```bash
   npm install
   npx prisma migrate resolve --applied 0_init
   npx prisma migrate deploy
   node test.js
   ```

## 3. Базова схема (`0_init`)

Командою `npx prisma db pull` Prisma зчитала 8 таблиць з ЛР5 (`club`, `client`, `tariff`, `membership`, `payment`, `trainer`, `groupclass`, `booking`) у `schema.prisma`.
Таблиці в базі вже існували, тому стартову міграцію `0_init` згенеровано через `prisma migrate diff` і позначено як застосовану (`prisma migrate resolve --applied 0_init`). Так Prisma знає, з якого стану починається історія змін.

Prisma попередила, що не підтримує `CHECK`-обмеження в схемі. Вони лишаються в базі, але не відображаються в `schema.prisma`.

![Базовий стан](screenshots/01_baseline_status.png)

## 4. Міграція 1: `add_trainer_review` (нова таблиця)

**Що і навіщо.** Клієнти можуть залишати відгук про тренера з оцінкою. Це нова сутність, тому створено таблицю `trainer_review` зі зв'язками до `trainer` і `client` (1:N з кожного боку).

**До:** таблиці відгуків немає.
**Після** (`schema.prisma`):
```prisma
model trainer_review {
  review_id  Int      @id @default(autoincrement())
  trainer_id Int
  client_id  Int
  rating     Int
  comment    String?  @db.VarChar(255)
  created_at DateTime @default(now()) @db.Timestamp(6)
  trainer    trainer  @relation(fields: [trainer_id], references: [trainer_id])
  client     client   @relation(fields: [client_id], references: [client_id])
}
```
Згенерований SQL (`migration.sql`, фрагмент):
```sql
CREATE TABLE "trainer_review" (
    "review_id" SERIAL NOT NULL,
    "trainer_id" INTEGER NOT NULL,
    "client_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" VARCHAR(255),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "trainer_review_pkey" PRIMARY KEY ("review_id")
);
ALTER TABLE "trainer_review" ADD CONSTRAINT "trainer_review_trainer_id_fkey"
    FOREIGN KEY ("trainer_id") REFERENCES "trainer"("trainer_id") ...;
```
Команда: `npx prisma migrate dev --name add_trainer_review`

![add_trainer_review](screenshots/02_add_trainer_review.png)

## 5. Міграція 2: `add_client_is_active` (нове поле)

**Що і навіщо.** Потрібно позначати клієнтів, які більше не відвідують клуб, не видаляючи їх (історія абонементів і оплат зберігається). Додано поле `is_active` зі значенням за замовчуванням `true`, тому наявні клієнти автоматично стали активними.

**До:**
```prisma
model client {
  ...
  registration_date DateTime @default(dbgenerated("CURRENT_DATE")) @db.Date
}
```
**Після:**
```prisma
model client {
  ...
  registration_date DateTime @default(dbgenerated("CURRENT_DATE")) @db.Date
  is_active         Boolean  @default(true)
}
```
SQL:
```sql
ALTER TABLE "client" ADD COLUMN "is_active" BOOLEAN NOT NULL DEFAULT true;
```
Команда: `npx prisma migrate dev --name add_client_is_active`

![add_client_is_active](screenshots/03_add_client_is_active.png)

## 6. Міграція 3: `drop_client_birth_date` (видалення стовпця)

**Що і навіщо.** Поле `birth_date` необов'язкове і не використовується в жодному запиті ЛР3–ЛР5, тому його прибрано зі схеми. Prisma попередила про втрату даних цього стовпця, і зміну було підтверджено.

**До:** `birth_date DateTime? @db.Date` у моделі `client`.
**Після:** рядка немає.

SQL:
```sql
ALTER TABLE "client" DROP COLUMN "birth_date";
```
Команда: `npx prisma migrate dev --name drop_client_birth_date`

![drop_client_birth_date](screenshots/04_drop_birth_date.png)

## 7. Перевірка через Prisma Client

Скрипт `test.js`:
- вставляє відгук у нову таблицю (`prisma.trainer_review.create`) і читає тренерів разом з відгуками (`include: { trainerReviews: true }`);
- деактивує одного клієнта (`is_active: false`) і виводить список клієнтів.

Результат: в Анни Мельник з'явився відгук з оцінкою 5; у всіх клієнтів `is_active = true`, крім Максима Ткаченка; стовпця `birth_date` більше немає.

![Тренери з відгуками](screenshots/05a_prisma_trainer_reviews.png)
![Клієнти з is_active](screenshots/05b_prisma_client_is_active.png)
![Таблиця client](screenshots/06_client_table.png)

## 8. Висновок

Схему бази змінено трьома окремими міграціями: нова таблиця, нове поле і видалення стовпця. Кожна міграція має власну папку з SQL у `prisma/migrations/`, а Prisma зберігає список застосованих міграцій у таблиці `_prisma_migrations`. Тому другий учасник отримав ту саму схему командою `prisma migrate deploy`. Уже застосовані міграції не редагувалися: для кожної зміни створювалась нова.