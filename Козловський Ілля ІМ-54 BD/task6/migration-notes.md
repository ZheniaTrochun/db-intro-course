# Лабораторна робота 6. Міграції схем за допомогою Prisma ORM

Виконав: Козловський Ілля Олегович, група ІМ-54  
Тема: система прокату фільмів

## 1. Файли

| Файл | Що містить |
|---|---|
| `lab6_setup.sql` | База з лабораторної 5: 10 таблиць у 3NF і тестові дані |
| `prisma/schema.prisma` | Кінцева схема Prisma |
| `prisma/migrations/` | Початкова міграція `0_init` і три міграції зі змінами |
| `test.js` | Перевірка схеми через Prisma Client |
| `env.example` | Приклад файлу `.env` з адресою бази |
| `package.json`, `package-lock.json` | Залежності проєкту, Prisma 6.19.3 |

## 2. Порядок запуску

Потрібні PostgreSQL з `docker-compose.yml` курсу та Node.js.

1. Створити порожню базу `film_rental` і виконати в ній `lab6_setup.sql`.
2. Скопіювати `env.example` у файл `.env`. Якщо пароль або порт інші, змінити їх там.
3. Виконати в папці `task6`:

```bash
npm install
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma generate
npx prisma migrate status
node test.js
```

**Очікуваний результат:** `migrate deploy` застосовує три міграції, `migrate status` виводить `Database schema is up to date!`, а `test.js` показує дані з розділу 7.

`migrate resolve` потрібна, бо таблиці з `0_init` у базі вже є. Вона лише позначає цю міграцію виконаною. Щоб повторити перевірку, треба знову почати з `lab6_setup.sql`.

## 3. Аналіз існуючої схеми

Команда `npx prisma db pull` зчитала базу з лабораторної 5 і створила 10 моделей у `schema.prisma`.

Prisma не підтримує кирилицю в назвах значень enum, тому ці значення вона закоментувала. Їх додано вручну: латинська назва для коду, а справжнє значення в базі вказано в `@map`.

До:

```prisma
enum payment_type {
  // прокат @map("прокат")
  // штраф @map("штраф")
}
```

Після:

```prisma
enum payment_type {
  rent @map("прокат")
  fine @map("штраф")
}
```

Так само виправлено `copy_status` і `payment_method`. Дані в базі при цьому не змінюються.

### Початкова міграція `0_init`

База існувала до появи Prisma, тому її початковий стан записано в міграцію `0_init`. Вона містить `CREATE TABLE` з лабораторної 5 разом з обмеженнями `CHECK` та унікальним частковим індексом, які не можна описати в `schema.prisma`.

Наступні міграції згенеровано Prisma як різницю між двома версіями `schema.prisma`.

## 4. Міграція `add_review_table`: нова таблиця

**Що змінено:** додано модель `review`, у якій клієнти залишають відгуки про фільми. Один клієнт може залишити один відгук про фільм.

До: моделі `review` немає.

Після:

```prisma
model review {
  review_id   Int      @id @default(autoincrement())
  customer_id Int
  film_id     Int
  rating      Int      @db.SmallInt
  comment     String?  @db.VarChar(500)
  created_at  DateTime @default(now()) @db.Timestamp(6)
  customer    customer @relation(fields: [customer_id], references: [customer_id], onDelete: Cascade, onUpdate: NoAction)
  film        film     @relation(fields: [film_id], references: [film_id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([customer_id, film_id])
}
```

У моделі `customer` і `film` додано зворотне поле `review review[]`.

SQL міграції `20261218010500_add_review_table`:

```sql
-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "customer_id" INTEGER NOT NULL,
    "film_id" INTEGER NOT NULL,
    "rating" SMALLINT NOT NULL,
    "comment" VARCHAR(500),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "review_customer_id_film_id_key" ON "review"("customer_id", "film_id");

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customer"("customer_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_film_id_fkey" FOREIGN KEY ("film_id") REFERENCES "film"("film_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddCheckConstraint
ALTER TABLE "review" ADD CONSTRAINT "review_rating_check" CHECK ("rating" BETWEEN 1 AND 5);
```

Останню команду додано вручну: `schema.prisma` не підтримує `CHECK`, а оцінка має бути від 1 до 5.

## 5. Міграція `add_is_active_to_film`: зміна таблиці

**Що змінено:** у `film` додано логічне поле `is_active`. Воно дає змогу прибрати фільм із прокату, не видаляючи його історію.

До:

```prisma
  studio_id     Int
  copy          copy[]
```

Після:

```prisma
  studio_id     Int
  is_active     Boolean         @default(true)
  copy          copy[]
```

SQL міграції `20261218011000_add_is_active_to_film`:

```sql
-- AlterTable
ALTER TABLE "film" ADD COLUMN     "is_active" BOOLEAN NOT NULL DEFAULT true;
```

Завдяки `DEFAULT true` усі наявні фільми одразу отримали значення `true`.

## 6. Міграція `drop_birth_year_from_director`: видалення стовпця

**Що змінено:** з `director` видалено `birth_year`, бо прокату ці дані не потрібні.

До:

```prisma
model director {
  director_id   Int             @id @default(autoincrement())
  full_name     String          @unique @db.VarChar(100)
  birth_year    Int             @db.SmallInt
  film_director film_director[]
}
```

Після:

```prisma
model director {
  director_id   Int             @id @default(autoincrement())
  full_name     String          @unique @db.VarChar(100)
  film_director film_director[]
}
```

SQL міграції `20261218011500_drop_birth_year_from_director`:

```sql
-- AlterTable
ALTER TABLE "director" DROP COLUMN "birth_year";
```

Разом зі стовпцем видаляються його дані та обмеження `CHECK`. Відновити їх можна лише з резервної копії.

## 7. Перевірка через Prisma Client

`test.js` додає два відгуки, позначає фільм «Дюна» неактивним і читає змінені таблиці. Його можна запускати кілька разів.

Вивід `node test.js`:

```text
Фільм із відгуками:
{
  "title": "Матриця",
  "is_active": true,
  "review": [
    {
      "rating": 5,
      "comment": "Чудовий фільм",
      "customer": {
        "last_name": "Мельник"
      }
    },
    {
      "rating": 4,
      "comment": null,
      "customer": {
        "last_name": "Шевчук"
      }
    }
  ]
}
Неактивні фільми: [ { film_id: 7, title: 'Дюна' } ]
Режисер без birth_year: { director_id: 1, full_name: 'Лана Вачовскі' }
Оцінку 10 відхилено базою: true
```

Вивід підтверджує всі три зміни: відгуки додаються та читаються разом із клієнтом, поле `is_active` працює, `birth_year` більше немає. Обмеження `CHECK` не приймає оцінку 10.

Дані також можна переглянути у веб-інтерфейсі командою `npx prisma studio`.
