# Лабораторна робота 6. Міграції Prisma

**Проєкт:** інтернет-книгарня «Літера»  
**Студент:** вписати ПІБ і групу

Схема після лабораторної 5 уже була в PostgreSQL. Prisma 6.19 її прочитала командою `npx prisma db pull` у [prisma/schema.prisma](../prisma/schema.prisma). Prisma 5.22 на Node 25 падає з `isError is not a function`, тому взята 6.19: команди `db pull` і `migrate` ті самі, що в завданні, а `url = env("DATABASE_URL")` лишається в `schema.prisma`.

CHECK-обмеження Prisma у схему не переносить. Вони як і раніше діють у базі, бо її створив SQL лабораторної 5.

## Базова міграція

`prisma/migrations/0001_init` — знімок уже наявної схеми 3НФ. Його позначено застосованим через `prisma migrate resolve --applied 0001_init`, без повторного створення таблиць. Далі кожна зміна — окрема міграція.

## 1. Таблиця відгуків

Було: моделі `reviews` не існувало, у `books` і `customers` не було зв’язку з відгуками.

Стало:

```prisma
model reviews {
  review_id   Int      @id @default(autoincrement())
  rating      Int
  comment     String?
  created_at  DateTime @default(now()) @db.Timestamp(6)
  book_id     Int
  customer_id Int
  books       books     @relation(fields: [book_id], references: [book_id])
  customers   customers @relation(fields: [customer_id], references: [customer_id])
}
```

Міграція `20261210210616_add_review_table` створює таблицю `reviews` і два зовнішні ключі. Застосована через `npx prisma migrate dev --name add-review-table`.

## 2. Поле ваги книги

Було: у `books` не було ваги.

Стало: `weight_grams Int @default(400)`.

Міграція `20261210210624_add_book_weight`:

```sql
ALTER TABLE "books" ADD COLUMN "weight_grams" INTEGER NOT NULL DEFAULT 400;
```

Наявні 15 книг отримали вагу 400 г.

## 3. Видалення складського коду

Було: `warehouse_code String @db.VarChar(10)`. Код складу вирішено вести в іншій системі.

Стало: стовпця немає.

`prisma migrate dev` у неінтерактивному середовищі зупинився на попередженні, що в стовпці ще є 15 значень. SQL міграції той самий, який Prisma генерує для видалення стовпця, і застосований через `prisma migrate deploy`:

```sql
ALTER TABLE "books" DROP COLUMN "warehouse_code";
```

Міграція: `20261210210700_drop_warehouse_code`.

Після неї `\d books` показує `weight_grams integer NOT NULL DEFAULT 400` і вже не показує `warehouse_code`. Зовнішній ключ категорії і CHECK на ціну, ISBN, рік і залишок на місці.

## Перевірка клієнтом Prisma

Скрипт [verify.js](verify.js) вставляє відгук і читає книгу разом із відгуками:

```json
{
  "reviewId": 1,
  "withReviews": [
    {
      "book_id": 1,
      "title": "Маруся Чурай",
      "weight_grams": 400,
      "reviews": [
        {
          "review_id": 1,
          "rating": 5,
          "comment": "Чудова книга, швидко приїхала.",
          "customer_id": 1
        }
      ]
    }
  ]
}
```

Той самий рядок є в таблиці `reviews`. Повний вивід: [verify-output.txt](verify-output.txt). Повторний запуск додасть ще один відгук.
