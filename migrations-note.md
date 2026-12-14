

## Migration-notes -  Лабораторна робота №6 

**База даних**: 'Clothing_store_db',

**Виконали:** студентки групи ІМ-53 Горічко Марта, Денісова Анна Та Денісова Тетяна

---

## Базова міграція: `0_init` (Baseline)
**Опис:** Оскільки база даних `Clothing_store_db` вже містила 7 таблиць (`category`, `customer`, `order`, `order_item`, `payment`, `product`, `product_item`) та 2 переліки (`order_status`, `payment_method`), початковий стан схеми було зафіксовано як базову міграцію без видалення існуючих даних.


---

## Міграція 1: `20261211193122_add_review_table`
**Опис змін:** Створено нову таблицю `review` для збереження відгуків покупців про товари та додано зв'язок `1:N` із таблицею `product`.

**Prisma Schema (до → після):**
```prisma
// До
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
}

// Після
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
  review              review[]
}

model review {
  review_id  Int     @id @default(autoincrement())
  rating     Int
  comment    String?
  product_id Int
  product    product @relation(fields: [product_id], references: [product_id], onDelete: NoAction, onUpdate: NoAction)
}
```

**Як це виглядає в SQL:**
```sql
-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "product_id" INTEGER NOT NULL,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "product"("product_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
```
![alt text](image-2.png)
---

## Міграція 2: `20261211193330product_in_stock`
**Опис змін:** До таблиці `product` додано логічне поле `in_stock` зі значенням за замовчуванням `true`.

**Prisma Schema (до → після):**
```prisma
// До
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
  review              review[]
}

// Після
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  in_stock            Boolean        @default(true)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
  review              review[]
}
```

**Як це виглядає в SQL:**
```sql
-- AlterTable
ALTER TABLE "product" ADD COLUMN     "in_stock" BOOLEAN NOT NULL DEFAULT true;
```

---

## Міграція 3: `20261211194045_rename_in_stock_to_is_available`
**Опис змін:** Поле `in_stock` у моделі `product` перейменовано на `is_available` (Prisma згенерувала видалення старого стовпця та створення нового зі значенням за замовчуванням `true`).

**Prisma Schema (до → після):**
```prisma
// До
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  in_stock            Boolean        @default(true)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
  review              review[]
}

// Після
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  is_available        Boolean        @default(true)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
  review              review[]
}
```

**Як це виглядає в SQL:**
```sql
-- AlterTable
ALTER TABLE "product" DROP COLUMN "in_stock",
ADD COLUMN     "is_available" BOOLEAN NOT NULL DEFAULT true;
```
![alt text](image-1.png)
---

## Міграція 4: `20261211194225_drop_product_description`
**Опис змін:** Із моделі `product` видалено необов'язковий стовпець `product_description`.

**Prisma Schema (до → після):**
```prisma
// До
model product {
  product_id          Int            @id @default(autoincrement())
  category_id         Int
  product_name        String         @db.VarChar(150)
  product_description String?
  product_price       Decimal        @db.Decimal(10, 2)
  is_available        Boolean        @default(true)
  category            category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item        product_item[]
  review              review[]
}

// Після
model product {
  product_id    Int            @id @default(autoincrement())
  category_id   Int
  product_name  String         @db.VarChar(150)
  product_price Decimal        @db.Decimal(10, 2)
  is_available  Boolean        @default(true)
  category      category       @relation(fields: [category_id], references: [category_id], onDelete: NoAction, onUpdate: NoAction)
  product_item  product_item[]
  review        review[]
}
```
![alt text](image.png)

**Як це виглядає в SQL:**
```sql
-- AlterTable
ALTER TABLE "product" DROP COLUMN "product_description";
```

---

## Перевірка та робота з даними у Prisma Studio

1. **Журнал міграцій (`_prisma_migrations`):** підтверджено успішне застосування всіх 5 міграцій (`0_init` та 4 міграцій змін схеми).
2. **Оновлена таблиця `product`:** стовпець `product_description` видалено, натомість присутній стовпець `is_available` зі значенням за замовчуванням `true`.
3. **Нова таблиця `review`:** додано та збережено тестовий запис, пов'язаний із товаром (`product_id = 1`):
   - `review_id`: `1`
   - `product_id`: `1`
   - `rating`: `5`
   - `comment`: `"Чудова якість та зручний крій"`