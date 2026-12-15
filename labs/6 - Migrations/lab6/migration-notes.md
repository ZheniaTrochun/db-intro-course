# Лабораторна робота №6. Міграції схеми за допомогою Prisma ORM

**Проєкт:** інтернет-магазин чаю пуер з доставкою по Україні.

## Мета роботи

Додати обрані товари клієнта, змінити таблицю товарів і видалити поле з таблиці клієнтів. Перевірити зміни через Prisma Client.

## Початкова схема

У копії бази з лабораторної №5 було 15 таблиць, 6 клієнтів і 8 товарів. Для перевірки початкової структури повторно виконав `npx prisma db pull --schema initial.prisma`. Результат зберіг у [initial.prisma](initial.prisma). У [робочій схемі](prisma/schema.prisma) назви моделей записані в однині. Наприклад, `@@map("customers")` пов’язує модель `Customer` з таблицею `customers`.

### [0_init](prisma/migrations/0_init/migration.sql)

До підключення Prisma таблиці вже містили дані. Командою `npx prisma migrate resolve --applied 0_init` позначив початкову міграцію як виконану. Структура таблиць і записи залишилися без змін. Для порожньої бази `0_init` створює таблиці без тестових записів.

**До реєстрації** Prisma прочитала поле телефону з таблиці `customers`.

```prisma
phone         String?   @db.VarChar(20)
```

**Після реєстрації** у базі залишилось те саме поле. У [файлі міграції](prisma/migrations/0_init/migration.sql) воно записане так.

```sql
phone         VARCHAR(20),
```

## Зміни схеми

### 1. [Обрані товари](prisma/migrations/20261212100000_add_wishlist_table/migration.sql)

До зміни клієнт міг замовити товар або залишити відгук. Окремого списку обраного не було.

**До зміни** у моделях були такі поля зв’язків.

```prisma
model Customer {
  // ...
  orders  Order[]
  reviews Review[]
}

model Product {
  // ...
  order_items    OrderItem[]
  reviews        Review[]
  shipment_items ShipmentItem[]
}
```

**Після зміни** в обидві моделі додано `wishlist_items WishlistItem[]`. Кожен запис в обраному містить пару ідентифікаторів і дату додавання.

```prisma
model WishlistItem {
  customer_id Int
  product_id  Int
  added_at    DateTime @default(now()) @db.Timestamp(6)

  customer    Customer @relation(fields: [customer_id], references: [customer_id], onDelete: Cascade)
  product     Product  @relation(fields: [product_id], references: [product_id], onDelete: Cascade)

  @@id([customer_id, product_id])
  @@map("wishlist_items")
}
```

```sql
CREATE TABLE wishlist_items (
    customer_id INTEGER REFERENCES customers (customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
    product_id  INTEGER REFERENCES products (product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    added_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id, product_id)
);
```

Первинний ключ не дозволяє одному клієнту двічі додати той самий чай.

### 2. [Доступність товару](prisma/migrations/20261212100100_add_product_is_active/migration.sql)

**До зміни** у моделі `Product` зберігався залишок товару.

```prisma
stock_qty       Int     @default(0)
producer_id     Int
```

**Після зміни** доступність можна змінити окремо від залишку.

```prisma
stock_qty       Int     @default(0)
producer_id     Int
is_active       Boolean @default(true)
```

```sql
ALTER TABLE products ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE;
```

Наприклад, у «Шен Улян» на складі є 10 упаковок. Щоб зняти чай з продажу, достатньо змінити `is_active` на `false`.

### 3. [Видалення номера телефону](prisma/migrations/20261212100200_drop_customer_phone/migration.sql)

**До зміни**

```prisma
model Customer {
  customer_id    Int      @id @default(autoincrement())
  full_name      String   @db.VarChar(100)
  email          String   @unique @db.VarChar(100)
  phone          String?  @db.VarChar(20)
  registered_at  DateTime @default(now()) @db.Timestamp(6)

  orders         Order[]
  reviews        Review[]
  wishlist_items WishlistItem[]

  @@map("customers")
}
```

**Після зміни**

```prisma
model Customer {
  customer_id    Int      @id @default(autoincrement())
  full_name      String   @db.VarChar(100)
  email          String   @unique @db.VarChar(100)
  registered_at  DateTime @default(now()) @db.Timestamp(6)

  orders         Order[]
  reviews        Review[]
  wishlist_items WishlistItem[]

  @@map("customers")
}
```

```sql
ALTER TABLE customers DROP COLUMN phone;
```

У чотирьох із шести клієнтів поле `phone` було заповнене. Після видалення стовпця ці номери в копії бази втрачено. Для пошуку клієнта використано унікальний `email`.

## Перевірка через migrate dev

В окремій базі створив порожні таблиці за скриптом `0_init`, виконав `db pull` і позначив `0_init` як застосовану. Після кожної зміни `schema.prisma` запускав `migrate dev`. Нижче наведено команди та рядки з виводу Prisma.

```text
npx prisma migrate dev --name add_wishlist_table --skip-generate
Applying migration `20261213170317_add_wishlist_table`
Your database is now in sync with your schema.

npx prisma migrate dev --name add_product_is_active --skip-generate
Applying migration `20261213170323_add_product_is_active`
Your database is now in sync with your schema.

npx prisma migrate dev --name drop_customer_phone --skip-generate
Applying migration `20261213170327_drop_customer_phone`
Your database is now in sync with your schema.
```

Prisma створила три нові папки з часом повторного запуску. У папці `prisma/migrations` залишив початкові файли, які вже застосовано до заповненої бази.

## Запуск на копії бази №5

Для перевірки потрібна окрема копія бази №5 з тестовими даними без попередніх міграцій Prisma. У папці `lab6` потрібно створити `.env` за зразком [.env.example](.env.example) та вказати адресу копії в `DATABASE_URL`.

```bash
npm ci
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma generate
npm run verify
```

Команду `migrate resolve` виконуємо один раз. Далі `migrate deploy` застосовує три готові міграції до наявних таблиць. Для повторної перевірки достатньо `npm run verify`.

## Порівняння схем

Для відтворення міграцій у змінній середовища `SHADOW_DATABASE_URL` вказав адресу окремої порожньої бази PostgreSQL. Prisma очищає її під час перевірки. У PowerShell виконав команду з папки `lab6`.

```powershell
npx.cmd prisma migrate diff --from-migrations prisma/migrations --to-schema-datamodel prisma/schema.prisma --shadow-database-url $env:SHADOW_DATABASE_URL --exit-code
```

```text
No difference detected.
```

Prisma не виявила розбіжностей між історією міграцій і моделями. Обмеження `CHECK` збережено в SQL початкової міграції. Їх Prisma не відображає у моделях.

## Перевірка через Prisma Client

У [test-client.js](test-client.js) клієнта знайдено за `oleksandr.o@example.com`, а товар за `PU-003`. Змінна `item` містить їхні ідентифікатори.

```js
await prisma.wishlistItem.upsert({
  where: { customer_id_product_id: item },
  create: item,
  update: {}
});

const wishlist = await prisma.wishlistItem.findMany({
  where: item,
  include: { customer: true, product: true }
});
```

Обидва запуски скрипту дали однаковий результат.

```text
1. Обрані товари (wishlist_items)
Олександр Оксюк PU-003 Шен Цзінмай
customer_id = 1 product_id = 3

2. Доступність товару (products.is_active)
PU-008 Шен Улян
До зміни: true
Після зміни: false
Після відновлення: true

3. Поля таблиці customers
customer_id, full_name, email, registered_at
Поле phone існує: false
```

![Результат виконання](prisma-client-output.png)

## Висновок

Після повторного запуску в обраному Олександра Оксюка залишився один запис про «Шен Цзінмай». «Шен Улян» знято з продажу й повернуто до початкового стану. У таблиці `customers` залишилося чотири поля.
