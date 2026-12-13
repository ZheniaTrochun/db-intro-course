# Лабораторна робота міграції схеми за допомогою Prisma

**Проєкт:** інтернет-магазин чаю пуер з доставкою по Україні.

## Мета роботи

Додати обрані товари клієнта, змінити таблицю товарів і видалити поле з таблиці клієнтів. Перевірити зміни через Prisma Client.

## Вихідні дані

Використано копію бази з лабораторної №5. У ній 15 таблиць, 6 клієнтів і 8 товарів. Початкову схему отримано командою `npx prisma db pull`. У [schema.prisma](prisma/schema.prisma) моделі названо в однині. Наприклад, `Product` відповідає таблиці `products` через `@@map("products")`.

## Міграції

[0_init](prisma/migrations/0_init/migration.sql) містить структуру таблиць з №5 без тестових записів. У заповненій базі ці таблиці вже є, тому початкову міграцію позначено як виконану.

| Міграція | До зміни | Після зміни |
|---|---|---|
| [add_wishlist_table](prisma/migrations/20261212100000_add_wishlist_table/migration.sql) | У моделях `Customer` і `Product` не було зв’язку для обраних товарів. | В обох моделях додано `wishlist_items WishlistItem[]`. Нова модель має ключ `@@id([customer_id, product_id])`. |
| [add_product_is_active](prisma/migrations/20261212100100_add_product_is_active/migration.sql) | `stock_qty Int @default(0)` | Поле `stock_qty` залишилося. Додано `is_active Boolean @default(true)`. |
| [drop_customer_phone](prisma/migrations/20261212100200_drop_customer_phone/migration.sql) | `phone String? @db.VarChar(20)` | `ALTER TABLE customers DROP COLUMN phone;` |

Складений ключ не дозволяє двічі додати той самий чай до обраного одного клієнта. Дату додавання зберігаємо в `added_at`.

У «Шен Улян» на складі є 10 упаковок. Щоб тимчасово зняти чай з продажу, достатньо змінити `is_active` на `false`. Кількість упаковок при цьому не змінюється.

Для пошуку клієнта використано унікальний `email`. Після видалення `phone` у копії бази втрачено чотири заповнені номери.

## Запуск

Для перевірки потрібна окрема копія бази №5 з тестовими даними без попередніх міграцій Prisma. У папці `lab6` потрібно створити `.env` за зразком [.env.example](.env.example) та вказати адресу копії в `DATABASE_URL`.

```bash
npm ci
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma generate
npm run verify
```

Команду `migrate resolve` виконуємо один раз. Для повторної перевірки достатньо `npm run verify`.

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

Після повторного запуску в обраному Олександра Оксюка залишився один запис про «Шен Цзінмай». «Шен Улян» знято з продажу й повернуто до початкового стану. У таблиці `customers` залишилося чотири поля. Команда `prisma migrate diff` не виявила розбіжностей зі схемою Prisma.
