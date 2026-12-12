1. Тема проекту
База даних для кафе.

2. Вимоги
Зберігати інформацію про клієнтів, працівників, позиції меню та замовлення кафе.

3. Дані для зберігання:
- клієнти (ім'я, телефон);
- працівники (ім'я, посада);
- позиції меню (назва, ціна, категорія);
- замовлення (дата, статус, клієнт, працівник, який прийняв замовлення);
- склад замовлення (які позиції меню, у якій кількості та за якою ціною).

4. Завдання користувачів:
- зареєструвати клієнта;
- прийняти замовлення та додати до нього позиції меню;
- змінити статус замовлення;
- переглянути продажі за позиціями, категоріями та клієнтами.

5. Бізнес-правила:
- ціна позиції меню більша за 0;
- кількість позиції в замовленні більша за 0;
- статус замовлення: `new`, `paid` або `cancelled`;
- телефон клієнта унікальний;
- кожне замовлення робить один клієнт і приймає один працівник;
- одна й та сама позиція меню входить до замовлення один раз (з указаною кількістю).

6. Діаграма
```mermaid
erDiagram
    customers ||--o{ orders : "робить"
    employees ||--o{ orders : "приймає"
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
    menu_items {
        int item_id PK
        varchar name
        numeric price
        int category_id
        varchar category_name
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
        varchar item_name
        int quantity
        numeric unit_price
    }
```

7. Сутності та атрибути
| Сутність | Атрибути | Первинний ключ |
|---|---|---|
| customers | customer_id, full_name, phone | customer_id |
| employees | employee_id, full_name, job_title | employee_id |
| menu_items | item_id, name, price, category_id, category_name | item_id |
| orders | order_id, order_date, status, customer_id, employee_id | order_id |
| order_items | order_id, item_id, item_name, quantity, unit_price | (order_id, item_id) |

8. Зв'язки
- customers - orders: один до багатьох. Один клієнт може зробити багато замовлень, кожне замовлення належить одному клієнту.
- employees - orders: один до багатьох. Один працівник може прийняти багато замовлень, кожне замовлення приймає один працівник.
- orders - menu_items: багато до багатьох. Замовлення містить кілька позицій меню, а позиція меню може входити до багатьох замовлень. Зв'язок реалізується асоціативною сутністю order_items.
- orders - order_items: один до багатьох.
- menu_items - order_items: один до багатьох.

9. Припущення та обмеження
- Позиція меню належить одній категорії.
- unit_price в order_items це ціна позиції на момент замовлення.
- Замовлення має принаймні одного клієнта і одного працівника.