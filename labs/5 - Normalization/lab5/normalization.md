# Лабораторна робота №5. Нормалізація бази даних

**Проєкт:** інтернет-магазин чаю пуер з доставкою по Україні.

## Мета роботи

Привести таблиці магазину до третьої нормальної форми й перевірити, чи збереглися дані після перенесення.

## Вихідні дані

У puer.sql було 9 таблиць. Для переходу на нову схему з наявними даними використано [migrate.sql](migrate.sql). Для порожньої бази підготовлено [schema.sql](schema.sql).

За моїми умовами кожен виробник має один регіон, регіон належить одній префектурі, а поштовий індекс визначає місто.

## Ключі та функціональні залежності до нормалізації

| Таблиця | Ключі | Функціональні залежності |
|---|---|---|
| `customers` | `customer_id`, `email` | `customer_id → full_name, email, phone, registered_at`<br>`email → customer_id` |
| `products` | `product_id`, `sku` | `product_id → sku, name, tea_type, form, harvest_year, weight_g, price, stock_qty, producer_name, flavor_tags`<br>`sku → product_id`<br>`producer_name → producer_region`<br>`producer_region → region_prefecture` |
| `orders` | `order_id` | `order_id → customer_id, order_date, status, delivery_street, delivery_postal_code`<br>`delivery_postal_code → delivery_city` |
| `order_items` | `(order_id, product_id)` | `(order_id, product_id) → product_name, quantity, unit_price` |
| `payments` | `payment_id`, `order_id` | `payment_id → order_id, amount, method, status, paid_at`<br>`order_id → payment_id` |
| `reviews` | `review_id`, `(product_id, customer_id)` | `review_id → product_id, customer_id, rating, comment, created_at`<br>`(product_id, customer_id) → review_id` |
| `suppliers` | `supplier_id`, `name` | `supplier_id → name, city, contact_email`<br>`name → supplier_id` |
| `shipments` | `shipment_id`, `tracking_number` | `shipment_id → supplier_id, shipped_date, arrival_date, received_date, customs_status, tracking_number, shipping_cost`<br>`tracking_number → shipment_id` |
| `shipment_items` | `(shipment_id, product_id)` | `(shipment_id, product_id) → quantity, unit_cost` |

Через масив `products.flavor_tags` початкова схема загалом не відповідає 1НФ. У `orders` ключ простий, тому таблиця відповідає 2НФ. Залежність міста від індексу порушує 3НФ. Решта сім таблиць уже відповідають 3НФ.

## 1НФ. Смакові ноти

Для «Шен Іу» в одному полі зберігалися дві ноти, медова й квіткова. Масив розбито за допомогою `UNNEST`. Кожна нота має один запис у `flavors`, а для «Шен Іу» в `product_flavors` є два рядки.

```text
products(product_id PK, sku UNIQUE, name, tea_type, form, harvest_year, weight_g,
         price, stock_qty, producer_name, producer_region, region_prefecture)
flavors(flavor_id PK, name UNIQUE)
product_flavors(product_id FK, flavor_id FK, PK(product_id, flavor_id))
```

Після перенесення даних виконано `ALTER TABLE products DROP COLUMN flavor_tags;`.

## 2НФ. Перевірка складених ключів

На цьому етапі структура таблиць залишилася такою самою, як після переходу до 1НФ. У `products` і `orders` ключі прості. У `product_flavors` обидва поля входять до первинного ключа.

У `order_items` назва, кількість і ціна залежать від пари `(order_id, product_id)`. Наприклад, у замовленні №1 упаковка `PU-001` коштувала 500 грн, а в замовленні №4 вже 520 грн. За правилом BR6 назву також зберігаємо на момент покупки.

У `shipment_items` кількість і закупівельна ціна залежать від пари `(shipment_id, product_id)`. У `reviews` оцінка й коментар стосуються конкретної пари клієнта й товару.

## 3НФ. Виробники й адреси доставки

У товарах `PU-002` і `PU-004` двічі записано Menghai Tea Works, Менхай і Сішуанбаньна. Якщо виправити регіон лише в одному рядку, той самий виробник матиме два регіони. Після поділу таблиці достатньо змінити один запис у `producers`.

У замовленнях №1 і №6 для індексу `03056` повторювався Київ. Тепер місто зберігається в `postal_codes`. Індекс можна записати ще до оформлення першого замовлення, а після видалення останнього замовлення місто для цього індексу збережеться.

```text
prefectures(prefecture_id PK, name UNIQUE)
regions(region_id PK, name UNIQUE, prefecture_id FK)
producers(producer_id PK, name UNIQUE, region_id FK)
products(product_id PK, sku UNIQUE, name, tea_type, form, harvest_year, weight_g,
         price, stock_qty, producer_id FK)
postal_codes(postal_code PK, city)
orders(order_id PK, customer_id FK, order_date, status, delivery_street, delivery_postal_code FK)
```

Спочатку додано `producer_id` і заповнено його за назвою виробника. Після цього видалено зайві поля.

```sql
ALTER TABLE products ADD COLUMN producer_id INTEGER;

UPDATE products AS p
SET producer_id = pr.producer_id
FROM producers AS pr
WHERE pr.name = p.producer_name;

ALTER TABLE products
    ALTER COLUMN producer_id SET NOT NULL,
    ADD CONSTRAINT products_producer_id_fkey
        FOREIGN KEY (producer_id) REFERENCES producers (producer_id);

ALTER TABLE products
    DROP COLUMN producer_name,
    DROP COLUMN producer_region,
    DROP COLUMN region_prefecture;

ALTER TABLE orders
    ADD CONSTRAINT orders_delivery_postal_code_fkey
        FOREIGN KEY (delivery_postal_code) REFERENCES postal_codes (postal_code),
    DROP CONSTRAINT orders_delivery_postal_code_check,
    DROP COLUMN delivery_city;
```

[Оновлена ER-діаграма](er_diagram_normalized.png)

## Перевірка результатів

Запити з [checks.sql](checks.sql) виконано окремо після перенесення даних і після створення бази з нуля.

| № | Що перевірено | Результат у PostgreSQL |
|---|---|---|
| 5.1 | Кількість записів | 15 таблиць. Залишилося 8 товарів, 9 замовлень і 13 позицій. |
| 5.2 | Розбіжності між сумою платежу й вартістю позицій | 0 рядків. |
| 5.3 | Каталог | 8 товарів, 9 різних смакових нот і 16 зв’язків між ними. |
| 5.4 | Виручка за виробниками | 14 упаковок на 7 050 грн. |
| 5.5 | Замовлення з оплатою | 8 рядків. Для замовлення №8 платежу немає. |

## Висновок

Після нормалізації всі 15 таблиць відповідають 3НФ. Після перенесення даних і створення бази з нуля всі п’ять запитів дали однакові результати. Суми всіх 8 платежів збіглися з вартістю позицій відповідних замовлень.
