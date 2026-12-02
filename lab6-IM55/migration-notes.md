# Лабораторна робота 6 - міграції Prisma

## Налаштування Prisma (Варенко Катерина)

Підключено Prisma 6 до бази з лаб5 і виконано `npx prisma db pull`, який створив 9 моделей у `schema.prisma`. Щоб Prisma вважала наявну базу своєю і не пропонувала її скинути, було зроблено стартову міграцію `0_init` через `prisma migrate diff` і позначено її застосованою командою `prisma migrate resolve --applied 0_init`.

## Міграція 1: 20261201192109_add_is_active_to_address (Варенко Катерина)

Я додала до адреси новий стовпець `is_active`, тобто адресу, на яку вже є замовлення, видалити не можна (ON DELETE RESTRICT), але клієнт до прикладу міг переїхати і хоче прибрати стару адресу зі свого списку. Тепер її можна просто зробити неактивною, а історія замовлень лишиться. Для всіх наявних адрес значення за замовчуванням `true`.

**До:**

```prisma
model address {
  id          Int      @id @default(autoincrement())
  customer_id Int
  country     String   @db.VarChar(100)
  city        String   @db.VarChar(100)
  street      String   @db.VarChar(255)
  postal_code String?  @db.VarChar(20)
  customer    customer @relation(fields: [customer_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  orders      orders[]
}
```

**Після:**

```prisma
model address {
  id          Int      @id @default(autoincrement())
  customer_id Int
  country     String   @db.VarChar(100)
  city        String   @db.VarChar(100)
  street      String   @db.VarChar(255)
  postal_code String?  @db.VarChar(20)
  customer    customer @relation(fields: [customer_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  orders      orders[]
  is_active   Boolean  @default(true)
}
```

**SQL міграції:**

```sql
ALTER TABLE "address" ADD COLUMN "is_active" BOOLEAN NOT NULL DEFAULT true;
```

## Міграція 2: 20261201194436_add_review_table (Поліщук Анна)

Я додала нову таблицю `review` для відгуків покупців про книги. Кожен відгук пов'язаний з книгою (`book_id`) і з клієнтом, який його залишив (`customer_id`). Оцінка `rating` зберігається як ціле число від 1 до 5, текст відгуку `comment` необов'язковий, а `created_at` автоматично заповнюється часом створення.

Додаткові обмеження:

- `@@unique([book_id, customer_id])`: один клієнт може залишити лише один відгук на одну книгу;
- `ON DELETE CASCADE` для обох зовнішніх ключів: якщо видалити книгу або клієнта, їхні відгуки теж видаляться, бо без книги чи автора відгук не має сенсу;
- `CHECK ("rating" BETWEEN 1 AND 5)`: Prisma не вміє описувати CHECK-обмеження в `schema.prisma`, тому міграцію я створила з `npx prisma migrate dev --create-only --name add_review_table` і дописала цей рядок у `migration.sql` вручну, а потім застосувала через `npx prisma migrate dev`.

Перед міграцією я виконала `git pull`, `npm install` і `npx prisma migrate deploy`, щоб у моїй локальній базі вже були міграції `0_init` і `add_is_active_to_address`.

**До:** таблиці `review` не було, а в моделях `book` і `customer` не було зворотних зв'язків.

**Після:**

```prisma
model book {
  // ...наявні поля без змін
  review         review[]
}

model customer {
  // ...наявні поля без змін
  review     review[]
}

model review {
  id          Int      @id @default(autoincrement())
  book_id     Int
  customer_id Int
  rating      Int      @db.SmallInt
  comment     String?
  created_at  DateTime @default(now()) @db.Timestamp(6)
  book        book     @relation(fields: [book_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  customer    customer @relation(fields: [customer_id], references: [id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([book_id, customer_id])
}
```

**SQL міграції:**

```sql
CREATE TABLE "review" (
    "id" SERIAL NOT NULL,
    "book_id" INTEGER NOT NULL,
    "customer_id" INTEGER NOT NULL,
    "rating" SMALLINT NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "review_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "review_book_id_customer_id_key" ON "review"("book_id", "customer_id");

ALTER TABLE "review" ADD CONSTRAINT "review_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "book"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "review" ADD CONSTRAINT "review_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customer"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- додано вручну
ALTER TABLE "review" ADD CONSTRAINT "review_rating_check" CHECK ("rating" BETWEEN 1 AND 5);
```

**Перевірка:** відгук з `rating = 5` створюється разом зі зв'язками на книгу й клієнта; `rating = 6` база відхиляє (порушення `review_rating_check`); другий відгук того самого клієнта на ту саму книгу відхиляється з помилкою Prisma `P2002` (унікальність).

## Міграції 3 і 4: add_payment_note та drop_payment_note (Сітковська Аліна)

Моє завдання було показати видалення стовпця. Щоб не видаляти справжні дані таблиці payment (method, date, amount, status), я спочатку додала тестовий стовпець note, а потім його видалила. Це дві окремі міграції.

**Міграція 3: add_payment_note**

До: у моделі payment було 6 полів (id, order_id, amount, date, method, status).
Після: додано `note String? @db.VarChar(100)`. Поле необов'язкове, щоб старі рядки не зламались.

```sql
ALTER TABLE "payment" ADD COLUMN "note" VARCHAR(100);
```

**Міграція 4: drop_payment_note**

Поле note видалено зі схеми. Prisma попередила, що дані стовпця пропадуть, але він був порожній.

```sql
ALTER TABLE "payment" DROP COLUMN "note";
```
## Міграція 5: 20261202115924_rename_orders_date (Лобода Аліна)

Я перейменувала стовпець `date` у таблиці `orders` на `order_date`. Назва `date` занадто загальна, а `order_date` одразу показує, що це дата замовлення.

**До:**

```prisma
date       DateTime     @default(dbgenerated("CURRENT_DATE")) @db.Date
```

**Після:**

```prisma
order_date DateTime     @default(dbgenerated("CURRENT_DATE")) @db.Date
```

Prisma не розпізнає перейменування: вона бачить, що поле `date` зникло, а `order_date` з'явилося, тому генерує видалення і додавання стовпця. При створенні міграції вона попередила: `You are about to drop the column date on the orders table, which still contains 5 non-null values`.

**SQL, який згенерувала Prisma** (дати всіх замовлень було б втрачено):

```sql
/*
  Warnings:

  - You are about to drop the column `date` on the `orders` table.

*/
-- AlterTable
ALTER TABLE "orders" DROP COLUMN "date",
ADD COLUMN     "order_date" DATE NOT NULL DEFAULT CURRENT_DATE;
```

Тому я створила міграцію з `npx prisma migrate dev --name rename_orders_date --create-only`, замінила SQL вручну і застосувала через `npx prisma migrate dev`.

**SQL міграції після виправлення:**

```sql
ALTER TABLE "orders" RENAME COLUMN "date" TO "order_date";
```

**Перевірка:** після міграції всі 5 замовлень мають свої початкові дати (2025-09-01 … 2025-10-03), тобто дані збереглися.

## Перевірка через Prisma Client (Лобода Аліна)

Скрипт `test-prisma.js` перевіряє зміни всіх міграцій:

- додає відгук клієнта 1 на книгу 1 через `upsert` (повторний запуск оновлює той самий відгук, а не порушує обмеження «один відгук клієнта на книгу»);
- виводить адреси з полем `is_active` - у всіх `true`;
- виводить книги разом із відгуками - у книги 1 є новий відгук, у решти `review: []`;
- виводить платежі - стовпця `note` немає;
- виводить замовлення з полем `order_date` - дати збереглися після перейменування.

Запуск: `node test-prisma.js`

Адреси (is_active):
[
  {
    id: 1,
    city: 'Київ',
    street: 'вул. Борщагівська 14',
    is_active: true
  },
  {
    id: 2,
    city: 'Київ',
    street: 'просп. Берестейський 25',
    is_active: true
  },
  { id: 3, city: 'Нью-Йорк', street: 'вул. Зодчих 5', is_active: tru
e },
  {
    id: 4,
    city: 'Одеса',
    street: 'вул. Дерибасівська 12',
    is_active: true
  },
  { id: 5, city: 'Харків', street: 'вул. Соборна 3А', is_active: tru
e },
  {
    id: 6,
    city: 'Житомир',
    street: 'просп. Перемоги 2',
    is_active: true
  }
]
Книги з відгуками:
[
  {
    "id": 1,
    "title": "Гаррі Поттер і філософський камінь",
    "review": [
      {
        "rating": 5,
        "comment": "Чудова книга",
        "customer_id": 1
      }
    ]
  },
  {
    "id": 2,
    "title": "Бійцівський клуб",
    "review": []
  },
  {
    "id": 3,
    "title": "Воно",
    "review": []
  },
  {
    "id": 4,
    "title": "Маруся Чурай",
    "review": []
  },
  {
    "id": 5,
    "title": "Кобзар",
    "review": []
  },
  {
    "id": 6,
    "title": "Вбивство у Східному експресі",
    "review": []
  },
  {
    "id": 7,
    "title": "Переслідування Аделіни",
    "review": []
  }
]
Платежі (стовпця note немає):
[
  {
    id: 1,
    order_id: 1,
    amount: 350,
    date: 2025-09-02T00:00:00.000Z,
    method: 'картка',
    status: 'оплачено'
  },
  {
    id: 2,
    order_id: 2,
    amount: 600,
    date: 2025-09-16T00:00:00.000Z,
    method: 'готівка',
    status: 'оплачено'
  },
  {
    id: 3,
    order_id: 3,
    amount: 200,
    date: 2025-09-20T00:00:00.000Z,
    method: 'картка',
    status: 'очікує'
  },
  {
    id: 4,
    order_id: 4,
    amount: 260,
    date: 2025-10-01T00:00:00.000Z,
    method: 'готівка',
    status: 'очікує'
  },
  {
    id: 5,
    order_id: 5,
    amount: 860,
    date: 2025-10-03T00:00:00.000Z,
    method: 'картка',
    status: 'очікує'
  }
]
Замовлення (order_date):
[
  { id: 1, order_date: 2025-09-01T00:00:00.000Z, status: 'отримано'
},
  {
    id: 2,
    order_date: 2025-09-15T00:00:00.000Z,
    status: 'відправлено'
  },
  { id: 3, order_date: 2025-09-20T00:00:00.000Z, status: 'збирається
' },
  { id: 4, order_date: 2025-10-01T00:00:00.000Z, status: 'нове' },
  { id: 5, order_date: 2025-10-03T00:00:00.000Z, status: 'скасовано'
 }
]