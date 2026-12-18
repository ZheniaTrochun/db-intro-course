-- Лабораторна 4. Аналітичні запити книгарні «Літера».
-- Запускати на свіжих даних лабораторної 2, до скрипта OLTP.
-- Виручка рахується лише для статусів paid і shipped.
-- Мінімум: 4 агрегації, 3 типи JOIN, 3 підзапити.

-- ========== Агрегації ==========

-- A1. Базові агрегати по всьому магазину: COUNT, AVG, MIN, MAX, SUM.
SELECT
    (SELECT COUNT(*) FROM customers)              AS customers,
    (SELECT COUNT(*) FROM orders)                 AS orders,
    (SELECT COUNT(*) FROM books)                  AS books,
    (SELECT ROUND(AVG(price), 2) FROM books)      AS avg_book_price,
    (SELECT MIN(price) FROM books)                AS min_book_price,
    (SELECT MAX(price) FROM books)                AS max_book_price,
    (SELECT COALESCE(SUM(amount), 0) FROM payments) AS paid_total;

-- A2. GROUP BY: ціни книг у кожній категорії.
SELECT
    c.name AS category,
    COUNT(*) AS books_count,
    MIN(b.price) AS min_price,
    ROUND(AVG(b.price), 2) AS avg_price,
    MAX(b.price) AS max_price
FROM categories c
JOIN books b ON b.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY c.name;

-- A3. GROUP BY: скільки замовлень у кожному статусі.
SELECT status, COUNT(*) AS orders_count
FROM orders
GROUP BY status
ORDER BY status;

-- A4. GROUP BY за місяцем: виручка оплачених і відправлених замовлень.
SELECT
    date_trunc('month', o.ordered_at)::date AS month,
    COUNT(DISTINCT o.order_id) AS orders_count,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('paid', 'shipped')
GROUP BY date_trunc('month', o.ordered_at)
ORDER BY month;

-- A5. Багатотаблична агрегація: скільки заплатив кожен покупець.
SELECT
    cu.full_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers cu
JOIN orders o ON o.customer_id = cu.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('paid', 'shipped')
GROUP BY cu.customer_id, cu.full_name
ORDER BY total_spent DESC, cu.full_name;

-- A6. HAVING: категорії, чия виручка вища за середню виручку категорії.
-- Підзапит у HAVING.
SELECT c.name AS category, SUM(oi.quantity * oi.unit_price) AS revenue
FROM categories c
JOIN books b ON b.category_id = c.category_id
JOIN order_items oi ON oi.book_id = b.book_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status IN ('paid', 'shipped')
GROUP BY c.category_id, c.name
HAVING SUM(oi.quantity * oi.unit_price) > (
    SELECT AVG(cat_revenue)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS cat_revenue
        FROM books b2
        JOIN order_items oi2 ON oi2.book_id = b2.book_id
        JOIN orders o2 ON o2.order_id = oi2.order_id
        WHERE o2.status IN ('paid', 'shipped')
        GROUP BY b2.category_id
    ) category_totals
)
ORDER BY revenue DESC;

-- ========== JOIN ==========

-- J1. INNER JOIN: позиції замовлень разом із клієнтом і книгою.
SELECT
    o.order_id,
    cu.full_name,
    b.title,
    oi.quantity,
    oi.unit_price,
    o.status
FROM orders o
JOIN customers cu ON cu.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN books b ON b.book_id = oi.book_id
ORDER BY o.order_id, b.title;

-- J2. LEFT JOIN: усі клієнти, навіть без оплачених покупок (сума 0).
SELECT
    cu.full_name,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
FROM customers cu
LEFT JOIN orders o
    ON o.customer_id = cu.customer_id
   AND o.status IN ('paid', 'shipped')
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY cu.customer_id, cu.full_name
ORDER BY total_spent DESC, cu.full_name;

-- J3. RIGHT JOIN: усі категорії, включно з тими, де ще немає книг.
SELECT c.name AS category, COUNT(b.book_id) AS books_count
FROM books b
RIGHT JOIN categories c ON c.category_id = b.category_id
GROUP BY c.category_id, c.name
ORDER BY c.name;

-- J4. FULL JOIN: книги без акції і акція без конкретної книги лишаються у результаті.
SELECT b.title AS book, p.name AS promotion, p.discount_percent
FROM books b
FULL JOIN promotions p ON p.book_id = b.book_id
ORDER BY b.title NULLS LAST, p.name;

-- J5. CROSS JOIN: сітка «категорія × спосіб оплати», далі лівий JOIN до фактів продажів.
WITH methods AS (
    SELECT method
    FROM (VALUES ('card'), ('cash'), ('invoice')) AS m(method)
),
grid AS (
    SELECT c.category_id, c.name AS category, m.method
    FROM categories c
    CROSS JOIN methods m
),
sales AS (
    SELECT b.category_id, p.method, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM payments p
    JOIN orders o ON o.order_id = p.order_id
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN books b ON b.book_id = oi.book_id
    GROUP BY b.category_id, p.method
)
SELECT g.category, g.method, COALESCE(s.revenue, 0) AS revenue
FROM grid g
LEFT JOIN sales s
    ON s.category_id = g.category_id
   AND s.method = g.method
ORDER BY g.category, g.method;

-- ========== Підзапити ==========

-- S1. Підзапит у WHERE: книги дорожчі за середню ціну каталогу.
SELECT title, price
FROM books
WHERE price > (SELECT AVG(price) FROM books)
ORDER BY price DESC, title;

-- S2. Підзапит у WHERE: клієнти, у яких є відправлене замовлення.
SELECT full_name, email
FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM orders WHERE status = 'shipped'
)
ORDER BY full_name;

-- S3. Скалярний підзапит у SELECT: скільки книг у кожній категорії, включно з нулями.
SELECT
    c.name AS category,
    (
        SELECT COUNT(*)
        FROM books b
        WHERE b.category_id = c.category_id
    ) AS books_count
FROM categories c
ORDER BY c.name;

-- S4. EXISTS: клієнти, які купували детектив (категорія оплаченого або відправленого замовлення).
SELECT cu.full_name
FROM customers cu
WHERE EXISTS (
    SELECT 1
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN books b ON b.book_id = oi.book_id
    JOIN categories c ON c.category_id = b.category_id
    WHERE o.customer_id = cu.customer_id
      AND o.status IN ('paid', 'shipped')
      AND c.name = 'Детектив'
)
ORDER BY cu.full_name;

-- S5. Звірка двох незалежних підрахунків виручки. Суми мають збігатися.
SELECT
    (SELECT SUM(amount) FROM payments) AS payments_sum,
    (
        SELECT SUM(oi.quantity * oi.unit_price)
        FROM order_items oi
        JOIN orders o ON o.order_id = oi.order_id
        WHERE o.status IN ('paid', 'shipped')
    ) AS lines_sum;

-- Бонус: віконна функція RANK за сумою покупок.
SELECT
    full_name,
    total_spent,
    RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM (
    SELECT
        cu.full_name,
        COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
    FROM customers cu
    LEFT JOIN orders o
        ON o.customer_id = cu.customer_id
       AND o.status IN ('paid', 'shipped')
    LEFT JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY cu.customer_id, cu.full_name
) spend
ORDER BY spend_rank, full_name;
