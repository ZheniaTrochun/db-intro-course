# Звіт про міграції схеми (Лабораторна робота 6)

- **База даних:** `shop_db` (PostgreSQL, `localhost:5432`)
- **ORM:** Prisma `v7.10.1`
- **Проєкт:** `prisma-lab6`
- **Ініціалізація та базова міграція:** виконано `npx prisma db pull` для отримання початкової схеми з 6 моделей (`categories`, `customers`, `order_items`, `orders`, `payments`, `products`) та сформовано базову міграцію `0_init`.

---

## 1. Міграція `add-review-table` (`20261206164850_add_review_table`)

- **Що змінено:** додано нову таблицю/модель `reviews` для відгуків на товари та зв'язок «один-до-багатьох» (`products` → `reviews`) з каскадним видаленням (`onDelete: Cascade`).

**До:**
```prisma
model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(120)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
}
```

**Після:**
```prisma
model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(120)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
  reviews        reviews[]
}

model reviews {
  review_id  Int      @id @default(autoincrement())
  product_id Int
  rating     Int
  comment    String?
  created_at DateTime @default(now())
  products   products @relation(fields: [product_id], references: [product_id], onDelete: Cascade)
}
```

---

## 2. Міграція `add-product-field` (`20261206170030_add_product_field`)

- **Що змінено:** до моделі `products` додано булеве поле `in_stock` зі значенням за замовчуванням `true`.

**До:**
```prisma
model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(120)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
  reviews        reviews[]
}
```

**Після:**
```prisma
model products {
  product_id     Int           @id @default(autoincrement())
  category_id    Int
  name           String        @db.VarChar(120)
  price          Decimal       @db.Decimal(10, 2)
  stock_quantity Int           @default(0)
  in_stock       Boolean       @default(true)
  order_items    order_items[]
  categories     categories    @relation(fields: [category_id], references: [category_id], onUpdate: NoAction)
  reviews        reviews[]
}
```

---

## 3. Міграція `drop-category-description` (`20261206170120_drop_category_description`)

- **Що змінено:** видалено необов'язкове поле `description` з моделі `categories`.

**До:**
```prisma
model categories {
  category_id Int        @id @default(autoincrement())
  name        String     @unique @db.VarChar(80)
  description String?
  products    products[]
}
```

**Після:**
```prisma
model categories {
  category_id Int        @id @default(autoincrement())
  name        String     @unique @db.VarChar(80)
  products    products[]
}
```

---

## 4. Перевірка схеми та даних

- Згенеровано клієнт за допомогою `npx prisma generate`.
- Запущено **Prisma Studio** (`npx prisma studio`, `http://localhost:49152`), перевірено наявність таблиці `reviews`, поля `in_stock` у `products`, видалення `description` у `categories` та стан усіх міграцій у `_prisma_migrations`, а також додано тестовий запис у таблицю `reviews`[cite: 2, 3].
