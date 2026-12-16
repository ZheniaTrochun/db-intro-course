# Схема БД
```mermaid
erDiagram
  customer ||--o{ address : has
  address ||--o{ orders : receives
  orders ||--o{ order_item : contains
  product ||--o{ order_item : in
  orders ||--o{ payment : paid_by
  category ||--o{ product : groups
  category ||--o| category_details : describes
  customer ||--o{ review : writes
  product ||--o{ review : gets
```
Повні типи й обмеження: `prisma/schema.prisma` та SQL-міграції.

| Таблиця | PK | Призначення та обмеження |
|---|---|---|
| customer | customer_id | клієнти; email UNIQUE, непорожні імена |
| address | address_id | адреси; FK customer |
| category | category_id | категорії; name UNIQUE |
| category_details | category_id | опис; FK category, CASCADE |
| product | product_id | товари; price > 0, stock_qty >= 0, version, is_active |
| orders | order_id | замовлення; FK address, CHECK status |
| order_item | order_id, product_id | позиції; quantity >= 1, unit_price > 0 |
| payment | payment_id | платежі; amount > 0, CHECK method, status, paid_at |
| review | review_id | відгуки; rating 1–5, UNIQUE(customer, product) |

## Рішення
3НФ: неключові атрибути залежать лише від ключа; сума замовлення не зберігається, а обчислюється. `unit_price` фіксує ціну на момент покупки. Індекси: orders(status, order_date), product(category_id, price), order_item(product_id), address(customer_id).
