-- Лабораторна 2. Тестові дані книгарні «Літера» (щонайменше 3–5 рядків у кожній таблиці).

INSERT INTO categories (category_id, name, description) VALUES
    (1, 'Художня проза',        'Романи та оповідання'),
    (2, 'Поезія',               'Вірші та поеми'),
    (3, 'Дитяча література',    'Книги для дітей'),
    (4, 'Науково-популярна',    'Наука для широкого читача'),
    (5, 'Бізнес',               'Підприємництво та управління'),
    (6, 'Детектив',             'Детективна проза'),
    (7, 'Програмування',        'Програмування та інженерія ПЗ'),
    (8, 'Історія',              'Історичні дослідження');

INSERT INTO authors (author_id, full_name, birth_year, country) VALUES
    (1,  'Ліна Костенко',           1930, 'Україна'),
    (2,  'Іван Франко',             1856, 'Україна'),
    (3,  'Джордж Орвелл',           1903, 'Велика Британія'),
    (4,  'Агата Крісті',            1890, 'Велика Британія'),
    (5,  'Ювал Ной Харарі',         1976, 'Ізраїль'),
    (6,  'Ерік Ріс',                1978, 'США'),
    (7,  'Всеволод Нестайко',       1930, 'Україна'),
    (8,  'Роберт Мартін',           1952, 'США'),
    (9,  'Валер’ян Підмогильний',   1901, 'Україна'),
    (10, 'Леся Українка',           1871, 'Україна');

INSERT INTO books (
    book_id, isbn, title, category_id, category_name,
    publication_year, price, stock_qty, page_count, warehouse_code, author_list
) VALUES
    (1,  '9789660300011', 'Маруся Чурай',                         2, 'Поезія',            1979, 320.00, 12, 180, 'WH-P-01', 'Ліна Костенко'),
    (2,  '9789660300028', 'Записки українського самашедшого',     1, 'Художня проза',     2010, 280.00,  8, 416, 'WH-P-02', 'Ліна Костенко'),
    (3,  '9789660300035', 'Захар Беркут',                         1, 'Художня проза',     1883, 250.00, 15, 250, 'WH-P-03', 'Іван Франко'),
    (4,  '9789660300042', 'Лісова пісня',                         2, 'Поезія',            1911, 210.00, 10, 120, 'WH-P-04', 'Леся Українка'),
    (5,  '9789660300059', '1984',                                 1, 'Художня проза',     1949, 290.00, 20, 328, 'WH-F-01', 'Джордж Орвелл'),
    (6,  '9789660300066', 'Колгосп тварин',                       1, 'Художня проза',     1945, 240.00,  9, 140, 'WH-F-02', 'Джордж Орвелл'),
    (7,  '9789660300073', 'Вбивство у «Східному експресі»',       6, 'Детектив',          1934, 260.00, 14, 270, 'WH-D-01', 'Агата Крісті'),
    (8,  '9789660300080', 'Вбивство Роджера Екройда',             6, 'Детектив',          1926, 255.00,  7, 240, 'WH-D-02', 'Агата Крісті'),
    (9,  '9789660300097', 'Sapiens: Людина розумна',              4, 'Науково-популярна', 2011, 450.00, 18, 512, 'WH-N-01', 'Ювал Ной Харарі'),
    (10, '9789660300103', 'Homo Deus: Людина божественна',        4, 'Науково-популярна', 2015, 470.00,  6, 450, 'WH-N-02', 'Ювал Ной Харарі'),
    (11, '9789660300110', 'Тореадори з Васюківки',                3, 'Дитяча література', 1973, 180.00, 22, 400, 'WH-C-01', 'Всеволод Нестайко'),
    (12, '9789660300127', 'Lean Startup',                         5, 'Бізнес',            2011, 520.00,  5, 280, 'WH-B-01', 'Ерік Ріс'),
    (13, '9789660300134', 'Clean Code',                           7, 'Програмування',     2008, 610.00,  4, 464, 'WH-B-02', 'Роберт Мартін'),
    (14, '9789660300141', 'Місто',                                1, 'Художня проза',     1928, 230.00, 11, 380, 'WH-P-05', 'Валер’ян Підмогильний'),
    (15, '9789660300158', 'Українська класика: вибране',          2, 'Поезія',            2020, 300.00,  4, 220, 'WH-P-06', 'Іван Франко, Леся Українка');

INSERT INTO book_authors (book_id, author_id) VALUES
    (1, 1),
    (2, 1),
    (3, 2),
    (4, 10),
    (5, 3),
    (6, 3),
    (7, 4),
    (8, 4),
    (9, 5),
    (10, 5),
    (11, 7),
    (12, 6),
    (13, 8),
    (14, 9),
    (15, 2),
    (15, 10);

INSERT INTO promotions (promotion_id, name, book_id, discount_percent) VALUES
    (1, 'Весняна знижка на Sapiens',       9,    15.00),
    (2, 'Знижка на Clean Code',            13,   20.00),
    (3, 'Безкоштовна доставка від 700 грн', NULL,  0.00);

INSERT INTO customers (
    customer_id, full_name, email, phone,
    city_name, region_name, country_iso, country_name, registered_at
) VALUES
    (1, 'Олена Коваль',    'olena.koval@example.com',      '+380501112233', 'Київ',    'Київська',          'UA', 'Україна', '2024-01-15'),
    (2, 'Андрій Мельник',  'andrii.melnyk@example.com',    '+380671234567', 'Львів',   'Львівська',         'UA', 'Україна', '2024-02-02'),
    (3, 'Марія Шевченко',  'maria.shevchenko@example.com', '+380931112233', 'Одеса',   'Одеська',           'UA', 'Україна', '2024-03-11'),
    (4, 'Ігор Бондар',     'ihor.bondar@example.com',      '+380661234000', 'Харків',  'Харківська',        'UA', 'Україна', '2024-04-20'),
    (5, 'Софія Ткаченко',  'sofia.tkachenko@example.com',  NULL,            'Дніпро',  'Дніпропетровська',  'UA', 'Україна', '2024-05-05'),
    (6, 'Павло Кравчук',   'pavlo.kravchuk@example.com',   '+380501234567', 'Київ',    'Київська',          'UA', 'Україна', '2024-06-18'),
    (7, 'Анна Новак',      'anna.nowak@example.com',       '+48500111222',  'Варшава', 'Мазовецьке',        'PL', 'Польща',  '2024-07-01'),
    (8, 'Денис Лисенко',   'denys.lysenko@example.com',    NULL,            'Львів',   'Львівська',         'UA', 'Україна', '2024-08-22');

INSERT INTO orders (
    order_id, customer_id, customer_name, customer_email, ordered_at, status, shipping_city
) VALUES
    (1,  1, 'Олена Коваль',   'olena.koval@example.com',      '2025-01-12 11:00', 'shipped',   'Київ'),
    (2,  1, 'Олена Коваль',   'olena.koval@example.com',      '2025-03-02 14:20', 'paid',      'Київ'),
    (3,  2, 'Андрій Мельник', 'andrii.melnyk@example.com',    '2025-02-18 09:15', 'shipped',   'Львів'),
    (4,  3, 'Марія Шевченко', 'maria.shevchenko@example.com', '2025-04-05 16:40', 'shipped',   'Одеса'),
    (5,  4, 'Ігор Бондар',    'ihor.bondar@example.com',      '2025-05-20 12:05', 'paid',      'Харків'),
    (6,  5, 'Софія Ткаченко', 'sofia.tkachenko@example.com',  '2025-06-11 18:30', 'new',       'Дніпро'),
    (7,  6, 'Павло Кравчук',  'pavlo.kravchuk@example.com',   '2025-07-01 10:10', 'shipped',   'Київ'),
    (8,  7, 'Анна Новак',     'anna.nowak@example.com',       '2025-08-14 13:45', 'paid',      'Варшава'),
    (9,  2, 'Андрій Мельник', 'andrii.melnyk@example.com',    '2025-09-09 08:00', 'cancelled', 'Львів'),
    (10, 3, 'Марія Шевченко', 'maria.shevchenko@example.com', '2025-10-22 19:20', 'shipped',   'Одеса'),
    (11, 6, 'Павло Кравчук',  'pavlo.kravchuk@example.com',   '2025-11-03 15:00', 'new',       'Київ'),
    (12, 4, 'Ігор Бондар',    'ihor.bondar@example.com',      '2025-01-28 17:55', 'cancelled', 'Харків');

INSERT INTO order_items (order_id, book_id, quantity, unit_price, book_title) VALUES
    (1,  5,  1, 290.00, '1984'),
    (1,  9,  1, 450.00, 'Sapiens: Людина розумна'),
    (2,  1,  2, 320.00, 'Маруся Чурай'),
    (3,  12, 1, 520.00, 'Lean Startup'),
    (3,  13, 1, 610.00, 'Clean Code'),
    (4,  7,  1, 260.00, 'Вбивство у «Східному експресі»'),
    (4,  8,  1, 255.00, 'Вбивство Роджера Екройда'),
    (5,  9,  1, 450.00, 'Sapiens: Людина розумна'),
    (5,  10, 1, 470.00, 'Homo Deus: Людина божественна'),
    (6,  11, 3, 180.00, 'Тореадори з Васюківки'),
    (7,  3,  1, 250.00, 'Захар Беркут'),
    (7,  14, 1, 230.00, 'Місто'),
    (7,  2,  1, 280.00, 'Записки українського самашедшого'),
    (8,  5,  2, 290.00, '1984'),
    (9,  6,  1, 240.00, 'Колгосп тварин'),
    (10, 15, 1, 300.00, 'Українська класика: вибране'),
    (10, 4,  1, 210.00, 'Лісова пісня'),
    (11, 12, 1, 520.00, 'Lean Startup'),
    (12, 1,  1, 320.00, 'Маруся Чурай');

INSERT INTO payments (payment_id, order_id, amount, method, paid_at) VALUES
    (1, 1,  740.00,  'card',    '2025-01-12 11:05'),
    (2, 2,  640.00,  'card',    '2025-03-02 14:25'),
    (3, 3,  1130.00, 'invoice', '2025-02-18 09:40'),
    (4, 4,  515.00,  'card',    '2025-04-05 16:50'),
    (5, 5,  920.00,  'card',    '2025-05-20 12:10'),
    (6, 7,  760.00,  'cash',    '2025-07-01 10:20'),
    (7, 8,  580.00,  'card',    '2025-08-14 13:50'),
    (8, 10, 510.00,  'card',    '2025-10-22 19:30');

SELECT setval('categories_category_id_seq', (SELECT MAX(category_id) FROM categories));
SELECT setval('authors_author_id_seq', (SELECT MAX(author_id) FROM authors));
SELECT setval('books_book_id_seq', (SELECT MAX(book_id) FROM books));
SELECT setval('promotions_promotion_id_seq', (SELECT MAX(promotion_id) FROM promotions));
SELECT setval('customers_customer_id_seq', (SELECT MAX(customer_id) FROM customers));
SELECT setval('orders_order_id_seq', (SELECT MAX(order_id) FROM orders));
SELECT setval('payments_payment_id_seq', (SELECT MAX(payment_id) FROM payments));

SELECT 'categories' AS table_name, COUNT(*) AS rows FROM categories
UNION ALL SELECT 'authors', COUNT(*) FROM authors
UNION ALL SELECT 'books', COUNT(*) FROM books
UNION ALL SELECT 'book_authors', COUNT(*) FROM book_authors
UNION ALL SELECT 'promotions', COUNT(*) FROM promotions
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
ORDER BY table_name;
