# Лабораторна робота №5. Нормалізація бази даних

**Студент:** Притков Єгор Григорович
**Група:** ІМ-54
**База даних / схема:** PostgreSQL, `shop_db`

## 1. Функціональні залежності початкової схеми
- `customers`: `customer_id -> full_name, email, phone, shipping_address, created_at`; також `email -> customer_id`
- `categories`: `category_id -> name, description`; також `name -> category_id`
- `products`: `product_id -> category_id, name, price, stock_quantity`
- `orders`: `order_id -> customer_id, order_date, status, total_amount`
- `order_items`: `order_item_id -> order_id, product_id, quantity, unit_price`; також `(order_id, product_id) -> quantity, unit_price`
- `payments`: `payment_id -> order_id, payment_date, payment_method, amount, payment_status`

## 2. Поточна нормальна форма та порушення
Найвища нормальна форма початкової схеми — **2НФ**:
- **1НФ виконується:** усі поля містять атомарні значення, списків або повторюваних груп немає.
- **2НФ виконується:** таблиці мають первинні ключі (`*_id`), дані товарів винесено в `products`, а позиції замовлень — в `order_items`.
- **3НФ порушується:** у таблиці `orders` присутнє похідне/надлишкове поле `total_amount`, яке залежить від складу та кількості позицій у `order_items` (`SUM(quantity * unit_price)`). За зміни позицій замовлення без оновлення `total_amount` виникає аномалія оновлення та неузгодженість даних.

## 3. Покрокова нормалізація (1НФ → 2НФ → 3НФ)
- **Крок 1 (1НФ):** Перевірено таблиці `customers`, `categories`, `products`, `orders`, `order_items`, `payments` — усі атрибути атомарні, тому умови 1НФ дотримано.
- **Крок 2 (2НФ):** Перевірено ключі та залежності:
  - `customers(PK: customer_id, UQ: email)`
  - `categories(PK: category_id, UQ: name)`
  - `products(PK: product_id, FK: category_id -> categories.category_id)`
  - `orders(PK: order_id, FK: customer_id -> customers.customer_id)`
  - `order_items(PK: order_item_id, FK: order_id -> orders.order_id, FK: product_id -> products.product_id, UQ: (order_id, product_id))`
  - `payments(PK: payment_id, FK: order_id -> orders.order_id)`
  Часткових залежностей від складеного ключа немає, схема відповідає 2НФ.
- **Крок 3 (3НФ):** Видалено надлишковий стовпець `total_amount` із `orders`, щоб усунути дублювання та ризик розбіжностей:

```sql
ALTER TABLE orders
DROP COLUMN total_amount;
