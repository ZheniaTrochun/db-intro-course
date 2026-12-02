# Звіт до Лабораторної роботи №6: Міграції схеми бази даних (Prisma ORM)

## 1. Обраний інструмент та ініціалізація проєкту

Для керування змінами схеми бази даних PostgreSQL обрано **Prisma ORM (`prisma@6.19.3`, `@prisma/client@6.19.3`)** у середовищі Node.js (`v26.14.0`).

Оскільки в базі даних уже існувала нормалізована схема з 8 таблиць із Лабораторної роботи №5 (`categories`, `cities`, `customer_addresses`, `customers`, `order_items`, `orders`, `payments`, `products`), перед внесенням змін виконано інтроспекцію та стартовий знімок (baseline):
1. `npx prisma db pull` — автоматичне зчитування 8 існуючих таблиць із PostgreSQL у `prisma/schema.prisma`.
2. `npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script --output prisma/migrations/0_init/migration.sql` — генерація базового SQL-знімка.
3. `npx prisma migrate resolve --applied 0_init` — реєстрація базової міграції в системній таблиці `_prisma_migrations` без втрати наявних даних.

---

## 2. Послідовність ізольованих міграцій

Усі зміни схеми виконано атомарно через оновлення `prisma/schema.prisma` та генерацію окремих міграцій командою `npx prisma migrate dev --name <migration-name>`.

### 2.1. Міграція 1: Створення таблиці `reviews` (`20261202151625_add_reviews_table`)
Додано модель `reviews` для зберігання відгуків покупців про товари, а також зворотні зв'язки `reviews[]` у моделях `products` та `customers`.

**Фрагмент `prisma/schema.prisma` — ДО:**
```prisma
model customers {
  customer_id        Int                  @id @default(autoincrement())
  last_name          String               @db.VarChar(50)
  first_name         String               @db.VarChar(50)
  middle_name        String?              @db.VarChar(50)
  email              String               @unique @db.VarChar(255)
  phone              String               @db.VarChar(20)
  created_at         DateTime             @default(now()) @db.Timestamp(6)
  customer_addresses customer_addresses[]
  orders             orders[]
}

model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(150)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
}
```

**Фрагмент `prisma/schema.prisma` — ПІСЛЯ:**
```prisma
model customers {
  customer_id        Int                  @id @default(autoincrement())
  last_name          String               @db.VarChar(50)
  first_name         String               @db.VarChar(50)
  middle_name        String?              @db.VarChar(50)
  email              String               @unique @db.VarChar(255)
  phone              String               @db.VarChar(20)
  created_at         DateTime             @default(now()) @db.Timestamp(6)
  customer_addresses customer_addresses[]
  orders             orders[]
  reviews            reviews[]
}

model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(150)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
  reviews        reviews[]
}

model reviews {
  review_id   Int       @id @default(autoincrement())
  product_id  Int
  customer_id Int
  rating      Int
  comment     String?
  created_at  DateTime  @default(now()) @db.Timestamp(6)
  products    products  @relation(fields: [product_id], references: [product_id], onDelete: Cascade, onUpdate: NoAction)
  customers   customers @relation(fields: [customer_id], references: [customer_id], onDelete: Cascade, onUpdate: NoAction)
}
```

**Згенерований SQL (`prisma/migrations/20261202151625_add_reviews_table/migration.sql`):**
```sql
-- CreateTable
CREATE TABLE "reviews" (
    "review_id" SERIAL NOT NULL,
    "product_id" INTEGER NOT NULL,
    "customer_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reviews_pkey" PRIMARY KEY ("review_id")
);

-- AddForeignKey
ALTER TABLE "reviews" ADD CONSTRAINT "reviews_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("product_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "reviews" ADD CONSTRAINT "reviews_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("customer_id") ON DELETE CASCADE ON UPDATE NO ACTION;
```

---

### 2.2. Міграція 2: Додавання стовпця `is_available` (`20261202152149_add_is_available_to_products`)
До таблиці `products` додано логічний прапорець доступності товару зі значенням за замовчуванням `true`, що дозволило безпечно оновити структуру без порушення існуючих записів.

**Фрагмент `prisma/schema.prisma` — ДО:**
```prisma
model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(150)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
  reviews        reviews[]
}
```

**Фрагмент `prisma/schema.prisma` — ПІСЛЯ:**
```prisma
model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(150)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  is_available   Boolean       @default(true)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
  reviews        reviews[]
}
```

**Згенерований SQL (`prisma/migrations/20261202152149_add_is_available_to_products/migration.sql`):**
```sql
-- AlterTable
ALTER TABLE "products" ADD COLUMN     "is_available" BOOLEAN NOT NULL DEFAULT true;
```

---

### 2.3. Міграція 3: Видалення стовпця `description` (`20261202152349_drop_category_description`)
Із таблиці `categories` видалено необов'язковий текстовий стовпець `description`. Під час генерації Prisma CLI попередила про видалення даних у цьому стовпці та після підтвердження застосувала зміну.

**Фрагмент `prisma/schema.prisma` — ДО:**
```prisma
model categories {
  category_id Int        @id @default(autoincrement())
  name        String     @unique @db.VarChar(100)
  description String?
  products    products[]
}
```

**Фрагмент `prisma/schema.prisma` — ПІСЛЯ:**
```prisma
model categories {
  category_id Int        @id @default(autoincrement())
  name        String     @unique @db.VarChar(100)
  products    products[]
}
```

**Згенерований SQL (`prisma/migrations/20261202152349_drop_category_description/migration.sql`):**
```sql
-- AlterTable
ALTER TABLE "categories" DROP COLUMN "description";
```

---

## 3. Звірка назв таблиць, полів і запитів

Усі назви моделей, стовпців та методів у звіті узгоджені з файлами `prisma/schema.prisma`, SQL-міграціями у `prisma/migrations/` та перевірочним скриптом `test-migrations.js`:

| Об'єкт / операція | Назва таблиці (БД та `schema.prisma`) | Поля таблиці | Метод у `test-migrations.js` |
| :--- | :--- | :--- | :--- |
| **Нова таблиця відгуків** | `reviews` | `review_id`, `product_id`, `customer_id`, `rating`, `comment`, `created_at` | `prisma.reviews.create(...)` |
| **Оновлена таблиця товарів** | `products` | `product_id`, `category_id`, `name`, `price`, `stock_quantity`, **`is_available`** | `prisma.products.findFirst()`, `prisma.products.findUnique(...)` |
| **Оновлена таблиця категорій** | `categories` | `category_id`, `name` *(стовпець `description` видалено)* | `prisma.categories.findMany()` |
| **Таблиця клієнтів (FK)** | `customers` | `customer_id`, `last_name`, `first_name`, `middle_name`, `email`, `phone`, `created_at` | `prisma.customers.findFirst()` |

---

## 4. Порядок запуску файлів та перевірки

Для відтворення та перевірки міграцій у директорії `labs/6 - Migrations/` файли та команди запускаються у такій послідовності:

1. **`package.json` та `package-lock.json`** — встановлення пакетів `prisma` і `@prisma/client`:
   ```bash
   npm install
   ```
2. **`.env`** — налаштування рядка підключення до PostgreSQL:
   ```env
   DATABASE_URL="postgresql://postgres:PASSWORD@localhost:5432/postgres?schema=public"
   ```
3. **`prisma/schema.prisma` та `prisma/migrations/*/migration.sql`** — застосування всіх міграцій до бази даних та генерація Prisma Client:
   ```bash
   npx prisma migrate deploy
   npx prisma generate
   ```
4. **`test-migrations.js`** — виконання вставки у `reviews` та перевірочних вибірок із `products` і `categories`:
   ```bash
   node test-migrations.js
   ```
5. **Prisma Studio (опціонально для візуального перегляду таблиць):**
   ```bash
   npx prisma studio
   ```

---

## 5. Результати перевірки через Prisma Client та Prisma Studio

### 5.1. Виконання скрипту `test-migrations.js`

```javascript
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const product = await prisma.products.findFirst();
  const customer = await prisma.customers.findFirst();

  if (!product || !customer) {
    throw new Error('У базі немає товарів або клієнтів для перевірки');
  }

  const newReview = await prisma.reviews.create({
    data: {
      product_id: product.product_id,
      customer_id: customer.customer_id,
      rating: 5,
      comment: 'Чудовий товар, повністю відповідає опису!',
    },
  });
  console.log('1. Створений відгук:', newReview);

  const productWithReviews = await prisma.products.findUnique({
    where: { product_id: product.product_id },
    select: {
      product_id: true,
      name: true,
      price: true,
      is_available: true,
      reviews: true,
    },
  });
  console.log('2. Товар із полем is_available та відгуками:');
  console.log(JSON.stringify(productWithReviews, null, 2));

  const categories = await prisma.categories.findMany();
  console.log('3. Категорії після видалення description:', categories);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

**Вивід терміналу після `node test-migrations.js`:**
```text
1. Створений відгук: {
  review_id: 1,
  product_id: 1,
  customer_id: 1,
  rating: 5,
  comment: 'Чудовий товар, повністю відповідає опису!',
  created_at: 2026-12-02T15:27:44.361Z
}
2. Товар із полем is_available та відгуками:
{
  "product_id": 1,
  "name": "Google Pixel 9 Pro XL",
  "price": "38999",
  "is_available": true,
  "reviews": [
    {
      "review_id": 1,
      "product_id": 1,
      "customer_id": 1,
      "rating": 5,
      "comment": "Чудовий товар, повністю відповідає опису!",
      "created_at": "2026-12-02T15:27:44.361Z"
    }
  ]
}
3. Категорії після видалення description: [
  { category_id: 1, name: 'Смартфони' },
  { category_id: 2, name: 'Ноутбуки' },
  { category_id: 3, name: 'Аудіотехніка' },
  { category_id: 4, name: 'Аксесуари' }
]
```

### 5.2. Візуальна перевірка таблиць у Prisma Studio

1. **Нова таблиця `reviews` із доданим тестовим відгуком:**
   ![Таблиця reviews у Prisma Studio](./studio-1-reviews.png)

2. **Оновлена таблиця `products` із новим стовпцем `is_available = true`:**
   ![Таблиця products у Prisma Studio](./studio-2-products.png)

3. **Оновлена таблиця `categories` після видалення стовпця `description`:**
   ![Таблиця categories у Prisma Studio](./studio-3-categories.png)

---

## 6. Висновки

У ході виконання лабораторної роботи №6 я налаштував версіонування схеми бази даних PostgreSQL за допомогою **Prisma ORM**, виконав baseline-фіксацію існуючої структури з ЛР №5 та провів три ізольовані міграції: створення таблиці `reviews`, додавання поля `is_available` у `products` та видалення стовпця `description` із `categories`. Усі міграції успішно зафіксовані в системній таблиці `_prisma_migrations` та підтверджені як програмно через `@prisma/client`, так і візуально у **Prisma Studio** без втрати основних даних.