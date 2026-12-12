1. Таблиці
    1.1 employees
    | Стовпець | Тип | Обмеження |
    |---|---|---|
    | employee_id | SERIAL | PRIMARY KEY |
    | full_name | VARCHAR(100) | NOT NULL |
    | job_title | VARCHAR(50) | NOT NULL |

    1.2 customers
    | Стовпець | Тип | Обмеження |
    |---|---|---|
    | customer_id | SERIAL | PRIMARY KEY |
    | full_name | VARCHAR(100) | NOT NULL |
    | phone | VARCHAR(20) | NOT NULL, UNIQUE |

    1.3 menu_items
    | Стовпець | Тип | Обмеження |
    |---|---|---|
    | item_id | SERIAL | PRIMARY KEY |
    | name | VARCHAR(100) | NOT NULL |
    | price | NUMERIC(8,2) | NOT NULL, CHECK (price > 0) |
    | category_id | INTEGER | NOT NULL |
    | category_name | VARCHAR(50) | NOT NULL |

    1.4 orders
    | Стовпець | Тип | Обмеження |
    |---|---|---|
    | order_id | SERIAL | PRIMARY KEY |
    | order_date | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
    | status | VARCHAR(20) | NOT NULL, DEFAULT 'new', CHECK (status IN ('new', 'paid', 'cancelled')) |
    | customer_id | INTEGER | NOT NULL, FOREIGN KEY до customers(customer_id) |
    | employee_id | INTEGER | NOT NULL, FOREIGN KEY до employees(employee_id) |

    1.5 order_items
    | Стовпець | Тип | Обмеження |
    |---|---|---|
    | order_id | INTEGER | NOT NULL, FOREIGN KEY до orders(order_id) |
    | item_id | INTEGER | NOT NULL, FOREIGN KEY до menu_items(item_id) |
    | item_name | VARCHAR(100) | NOT NULL |
    | quantity | INTEGER | NOT NULL, CHECK (quantity > 0) |
    | unit_price | NUMERIC(8,2) | NOT NULL, CHECK (unit_price > 0) |

2. Пояснення
- orders.customer_id посилається на customers(customer_id).
- orders.employee_id посилається на employees(employee_id).
- order_items.order_id посилається на orders(order_id).
- order_items.item_id посилається на menu_items(item_id).
- Батьківські таблиці заповнюються раніше за дочірні.