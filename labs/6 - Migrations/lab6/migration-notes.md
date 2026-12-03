
## Міграція 1: Додавання нової таблиці `review` (`add_review_table`)

**Опис зміни:**  
Додано нову таблицю `review` для зберігання відгуків користувачів про товари.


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

## Міграція 4: Видалення зв'язку між `orders` та `payment_data` (`drop_orders_payment_relation`)

**Опис зміни:**

Видалено зовнішній ключ (зв'язок `@relation`) між таблицями `orders` та `payment_data`. При цьому сам стовпець `payment_data_id` у таблиці `orders` та всі дані в таблицях збережено.


**Зміни у `prisma/schema.prisma`:**

*До:*

```prisma
model orders {
  order_id            Int                  @id @default(autoincrement())
  customer_id         Int
  payment_data_id     Int
  shipping_address_id Int
  shipping_method     shipping_method_enum
  order_date          DateTime             @default(now()) @db.Timestamp(6)
  status              order_status_enum    @default(Pending)
  order_product       order_product[]
  customer            customer             @relation(fields: [customer_id], references: [customer_id], onUpdate: NoAction)
  payment_data        payment_data         @relation(fields: [payment_data_id, customer_id], references: [payment_data_id, customer_id], onUpdate: NoAction)
  address             address              @relation(fields: [shipping_address_id, customer_id], references: [address_id, customer_id], onUpdate: NoAction)
}

model payment_data {
  payment_data_id Int            @id @default(autoincrement())
  customer_id     Int
  card_type       card_type_enum
  card_mask       String         @db.VarChar(20)
  expiration_date String         @db.VarChar(5)
  is_default      Boolean        @default(false)
  deleted_at      DateTime?      @db.Timestamp(6)
  orders          orders[]
  customer        customer       @relation(fields: [customer_id], references: [customer_id], onUpdate: NoAction)

  @@unique([payment_data_id, customer_id], map: "uq_payment_customer")
}
```

*Після:*

```prisma
model orders {
  order_id            Int                  @id @default(autoincrement())
  customer_id         Int
  payment_data_id     Int
  shipping_address_id Int
  shipping_method     shipping_method_enum
  order_date          DateTime             @default(now()) @db.Timestamp(6)
  status              order_status_enum    @default(Pending)
  order_product       order_product[]
  customer            customer             @relation(fields: [customer_id], references: [customer_id], onUpdate: NoAction)
  address             address              @relation(fields: [shipping_address_id, customer_id], references: [address_id, customer_id], onUpdate: NoAction)
}

model payment_data {
  payment_data_id Int            @id @default(autoincrement())
  customer_id     Int
  card_type       card_type_enum
  card_mask       String         @db.VarChar(20)
  expiration_date String         @db.VarChar(5)
  is_default      Boolean        @default(false)
  deleted_at      DateTime?      @db.Timestamp(6)
  customer        customer       @relation(fields: [customer_id], references: [customer_id], onUpdate: NoAction)

  @@unique([payment_data_id, customer_id], map: "uq_payment_customer")
}
```

**Згенерований SQL (`migration.sql`):**

```sql
-- DropForeignKey
ALTER TABLE "orders" DROP CONSTRAINT "orders_payment_data_id_customer_id_fkey";
```

## Перевірка 

![alt text](image.png)
![alt text](image-1.png)
![alt text](image-2.png)
![alt text](image-3.png)