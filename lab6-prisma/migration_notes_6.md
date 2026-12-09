# Migration Notes — Лабораторна робота №6

- **База даних:** `clothing_store_db`
- **Виконали:** студентки групи ІМ-53 Горічко Марта, Денісова Анна та Денісова Тетяна

---

## 1. Базовий стан і підготовка контракту

Підключено робоче середовище до бази `clothing_store_db`, сформовано та емітовано початковий контракт (`npx prisma contract emit`) і зафіксовано підпис стану бази (`npx prisma db sign`).

---

## 2. Послідовні міграції 

### Міграція 1 (Анна): Додавання таблиці `review` та зв'язку з `product`
- **Що змінено та навіщо:** додано таблицю/модель `review` (`review_id`, `product_id`, `rating`, `comment`, індекс `idx_review_product_id`, зовнішній ключ на `product`) і зв'язок `reviews` у моделі `product`, щоб зберігати відгуки покупців про товари.


**До:**
```prisma
model Product {
  productId    Int           @id(map: "product_pkey") @default(autoincrement()) @map("product_id")
  categoryId   Int           @map("category_id")
  productPrice Decimal(precision: 10, scale: 2) @map("product_price")
  productItems ProductItem[]
  category     Category      @relation(fields: [categoryId], references: [categoryId], map: "product_category_id_fkey")

  @@map("product")
}
```

**Після:**
```prisma
model Product {
  productId    Int           @id(map: "product_pkey") @default(autoincrement()) @map("product_id")
  categoryId   Int           @map("category_id")
  productPrice Decimal(precision: 10, scale: 2) @map("product_price")
  productItems ProductItem[]
  reviews      Review[]
  category     Category      @relation(fields: [categoryId], references: [categoryId], map: "product_category_id_fkey")

  @@map("product")
}

model Review {
  reviewId  Int     @id @default(autoincrement()) @map("review_id")
  productId Int     @map("product_id")
  rating    Int
  comment   String?
  product   Product @relation(fields: [productId], references: [productId], map: "review_product_id_fkey")

  @@index([productId], map: "idx_review_product_id")
  @@map("review")
}
```
![alt text](image-1.png)
---

### Міграція 2 (Марта): Додавання поля `is_active` у `product`
- **Що змінено та навіщо:** до таблиці/моделі `product` додано логічне поле `isActive` (`@map("is_active")`) зі значенням за замовчуванням `true`, щоб відстежувати активність/доступність товару без ручного оновлення старих рядків.


**До:**
```prisma
productPrice Decimal(precision: 10, scale: 2) @map("product_price")
productItems ProductItem[]
reviews      Review[]
```

**Після:**
```prisma
productPrice Decimal(precision: 10, scale: 2) @map("product_price")
isActive     Boolean                              @default(true) @map("is_active")
productItems ProductItem[]
reviews      Review[]
```
![alt text](image-2.png)
---

### Міграція 3 (Тетяна): Видалення стовпця `product_description` з `product`
- **Що змінено та навіщо:** видалено стовпець `product_description` (`productDescription`) з моделі/таблиці `product`, виконано `npx prisma contract emit`, застосовано зміни до бази через `npx prisma db update` (з явним підтвердженням видалення) та оновлено підпис бази (`npx prisma db sign`).


**До:**
```prisma
productDescription String?                              @map("product_description")
productPrice       Decimal(precision: 10, scale: 2)      @map("product_price")
isActive           Boolean                              @default(true) @map("is_active")
```

**Після:**
```prisma
productPrice Decimal(precision: 10, scale: 2) @map("product_price")
isActive     Boolean                              @default(true) @map("is_active")
```
![alt text](image-3.png)
---

## 3. Перевірка роботи бази даних і результатів

Після застосування змін і фіксації стану бази виконано перевірку роботи з даними у `clothing_store_db`:
- **Через Prisma Studio** (`npx prisma studio` з рядком підключення без `?schema=public`): перевірено наявність таблиці `review`, коректний зв'язок із `product`, поле `is_active` (`true` за замовчуванням) та відсутність видаленого стовпця `product_description`.
- **Перевірка запитів / записів:** додавання та читання записів у таблицях проходять коректно, обмеження та зв'язки працюють без помилок.
![alt text](image.png)