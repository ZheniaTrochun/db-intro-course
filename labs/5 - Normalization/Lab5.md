1. Початкова схема
```
employees(employee_id PK, full_name, job_title)
customers(customer_id PK, full_name, phone)
menu_items(item_id PK, name, price, category_id, category_name)
orders(order_id PK, order_date, status, customer_id FK, employee_id FK)
order_items(order_id PK/FK, item_id PK/FK, item_name, quantity, unit_price)
```

2. Проблеми в даних
- У menu_items назва категорії повторюється в кожній позиції цієї категорії (Кава записана тричі). Зміна назви категорії потребує оновлення кількох рядків, а нову категорію без позиції додати неможливо.
- У order_items назва позиції повторюється в кожному замовленні, хоча вона вже зберігається в menu_items.name.

3. Функціональні залежності
employees:
- employee_id -> full_name, job_title
customers:
- customer_id -> full_name, phone
- phone -> customer_id (phone UNIQUE)
menu_items:
- item_id -> name, price, category_id, category_name
- category_id -> category_name
orders:
- order_id -> order_date, status, customer_id, employee_id
order_items:
- (order_id, item_id) -> item_name, quantity, unit_price
- item_id -> item_name

4. Нормальна форма початкової схеми
Найвища нормальна форма початкової схеми: 1NF.
- 1NF виконується: усі атрибути атомарні, повторюваних груп немає.
- employees, customers, orders у 3NF.
- order_items порушує 2NF: ключ складений (order_id, item_id), а item_name залежить лише від частини ключа (item_id -> item_name). Це часткова залежність.
- menu_items порушує 3NF: category_name залежить від неключового category_id (item_id -> category_id -> category_name). Це транзитивна залежність.

5. Крок 1: 1NF
Усі таблиці вже в 1NF, змін немає.

6. Крок 2: 2NF
Проблема: order_items(order_id, item_id, item_name, quantity, unit_price), де item_id -> item_name.
Рішення: видалити item_name з order_items. Назва позиції вже зберігається в menu_items.name, отримати її можна через JOIN за item_id.
Після кроку:
```
order_items(order_id PK/FK, item_id PK/FK, quantity, unit_price)
```
Тепер quantity і unit_price залежать від усього ключа (order_id, item_id). Дублювання назви позиції усунуто.
```sql
ALTER TABLE order_items DROP COLUMN item_name;
```

7. Крок 3: 3NF
Проблема: menu_items(item_id, name, price, category_id, category_name), де category_id -> category_name.
Рішення: винести категорії в окрему таблицю categories. У menu_items залишити лише category_id як зовнішній ключ.
Після кроку:
```
categories(category_id PK, name)
menu_items(item_id PK, name, price, category_id FK)
```
Назва категорії зберігається один раз, її зміна виконується в одному рядку, нову категорію можна додати без позицій.
```sql
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO categories (category_id, name)
SELECT DISTINCT category_id, category_name FROM menu_items;
SELECT setval(pg_get_serial_sequence('categories', 'category_id'), (SELECT MAX(category_id) FROM categories));
ALTER TABLE menu_items ADD CONSTRAINT menu_items_category_id_fkey FOREIGN KEY (category_id) REFERENCES categories(category_id);
ALTER TABLE menu_items DROP COLUMN category_name;
```

8. Остаточна схема (3NF)
```
employees(employee_id PK, full_name, job_title)
customers(customer_id PK, full_name, phone)
categories(category_id PK, name)
menu_items(item_id PK, name, price, category_id FK)
orders(order_id PK, order_date, status, customer_id FK, employee_id FK)
order_items(order_id PK/FK, item_id PK/FK, quantity, unit_price)
```

9. Оновлена діаграма

```mermaid
erDiagram
    customers ||--o{ orders : "робить"
    employees ||--o{ orders : "приймає"
    categories ||--o{ menu_items : "містить"
    orders ||--|{ order_items : "складається з"
    menu_items ||--o{ order_items : "входить до"

    customers {
        int customer_id PK
        varchar full_name
        varchar phone
    }
    employees {
        int employee_id PK
        varchar full_name
        varchar job_title
    }
    categories {
        int category_id PK
        varchar name
    }
    menu_items {
        int item_id PK
        varchar name
        numeric price
        int category_id FK
    }
    orders {
        int order_id PK
        timestamp order_date
        varchar status
        int customer_id FK
        int employee_id FK
    }
    order_items {
        int order_id PK
        int item_id PK
        int quantity
        numeric unit_price
    }
```