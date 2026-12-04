INSERT INTO clients (id, name, phone) VALUES
    (1, 'Олександр', '0501111111'),
    (2, 'Андрій', '0502222222'),
    (3, 'Іван', '0503333333'),
    (4, 'Олена', '0504444444'),
    (5, 'Марія', '0505555555');

INSERT INTO restaurant_tables (id, number, capacity) VALUES
    (1, 1, 2),
    (2, 2, 4),
    (3, 3, 4),
    (4, 4, 6),
    (5, 5, 8);

INSERT INTO menu_items (id, name, price) VALUES
    (1, 'Борщ', 120.00),
    (2, 'Піца', 250.00),
    (3, 'Салат', 150.00),
    (4, 'Паста', 200.00),
    (5, 'Чай', 50.00);

INSERT INTO orders (id, date, status, client_id, table_id) VALUES
    (1, '2026-12-01', 'Completed', 1, 1),
    (2, '2026-12-01', 'Completed', 2, 2),
    (3, '2026-12-02', 'Completed', 3, 3),
    (4, '2026-12-03', 'New', 4, 4),
    (5, '2026-12-03', 'New', 5, 5);

INSERT INTO order_items (id, quantity, unit_price, order_id, menu_item_id) VALUES
    (1, 2, 120.00, 1, 1),
    (2, 1, 250.00, 2, 2),
    (3, 2, 150.00, 3, 3),
    (4, 1, 200.00, 4, 4),
    (5, 3, 50.00, 5, 5);