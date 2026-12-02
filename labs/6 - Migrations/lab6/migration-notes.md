
## Міграція 1: Додавання нової таблиці `review` (`add_review_table`)

**Опис зміни:**  
Додано нову таблицю `review` для зберігання відгуків користувачів про товари.

**Команда:**
```bash
npx prisma migrate dev --name add_review_table
```

**Зміни у `prisma/schema.prisma`:**

*До:*
```prisma
model product {
  product_id     Int             @id @default(autoincrement())
  name           String          @db.VarChar(255)
  description    String?
  price          Decimal         @db.Decimal(12, 2)
  stock_quantity Int             @default(0)
  deleted_at     DateTime?       @db.Timestamp(6)
  order_product  order_product[]
}
```

*Після:*
```prisma
model product {
  product_id     Int             @id @default(autoincrement())
  name           String          @db.VarChar(255)
  description    String?
  price          Decimal         @db.Decimal(12, 2)
  stock_quantity Int             @default(0)
  deleted_at     DateTime?       @db.Timestamp(6)
  order_product  order_product[]
  review         review[]
}

model review {
  review_id  Int      @id @default(autoincrement())
  rating     Int
  comment    String?
  created_at DateTime @default(now()) @db.Timestamp(6)
  product_id Int
  product    product  @relation(fields: [product_id], references: [product_id], onDelete: Cascade)
}
```

**Згенерований SQL (`migration.sql`):**
```sql
-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "product_id" INTEGER NOT NULL,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "product"("product_id") ON DELETE CASCADE ON UPDATE CASCADE;
```

---

## Міграція 2: Зміна існуючої таблиці — додавання поля `sku` (`add_product_sku`)

**Опис зміни:**  
До існуючої таблиці `product` додано новий необов'язковий стовпець `sku` (артикул товару, `VARCHAR(64)`) з обмеженням унікальності (`@unique`).

**Команда:**
```bash
npx prisma migrate dev --name add_product_sku
```

**Зміни у `prisma/schema.prisma`:**

*До:*
```prisma
model product {
  product_id     Int             @id @default(autoincrement())
  name           String          @db.VarChar(255)
  description    String?
  price          Decimal         @db.Decimal(12, 2)
  stock_quantity Int             @default(0)
  deleted_at     DateTime?       @db.Timestamp(6)
  order_product  order_product[]
  review         review[]
}
```

*Після:*
```prisma
model product {
  product_id     Int             @id @default(autoincrement())
  sku            String?         @unique @db.VarChar(64)
  name           String          @db.VarChar(255)
  description    String?
  price          Decimal         @db.Decimal(12, 2)
  stock_quantity Int             @default(0)
  deleted_at     DateTime?       @db.Timestamp(6)
  order_product  order_product[]
  review         review[]
}
```

**Згенерований SQL (`migration.sql`):**
```sql
-- AlterTable
ALTER TABLE "product" ADD COLUMN "sku" VARCHAR(64);

-- CreateIndex
CREATE UNIQUE INDEX "product_sku_key" ON "product"("sku");
```

---

## Міграція 3: Видалення стовпця `description` (`drop_product_description`)

**Опис зміни:**  
З таблиці `product` видалено застарілий стовпець `description`. Оскільки операція видаляє дані стовпця назавжди, під час застосування міграції було підтверджено попередження Prisma.

**Команда:**
```bash
npx prisma migrate dev --name drop_product_description
```

**Зміни у `prisma/schema.prisma`:**

*До:*
```prisma
model product {
  product_id     Int             @id @default(autoincrement())
  sku            String?         @unique @db.VarChar(64)
  name           String          @db.VarChar(255)
  description    String?
  price          Decimal         @db.Decimal(12, 2)
  stock_quantity Int             @default(0)
  deleted_at     DateTime?       @db.Timestamp(6)
  order_product  order_product[]
  review         review[]
}
```

*Після:*
```prisma
model product {
  product_id     Int             @id @default(autoincrement())
  sku            String?         @unique @db.VarChar(64)
  name           String          @db.VarChar(255)
  price          Decimal         @db.Decimal(12, 2)
  stock_quantity Int             @default(0)
  deleted_at     DateTime?       @db.Timestamp(6)
  order_product  order_product[]
  review         review[]
}
```

**Згенерований SQL (`migration.sql`):**
```sql
-- AlterTable
ALTER TABLE "product" DROP COLUMN "description";
```

---

## Перевірка 

![alt text](image.png)
![alt text](image-1.png)

