-- Лабораторна робота №4: аналітичні SQL-запити (OLAP)
-- Предметна область: інтернет-магазин електроніки
-- Перед запуском виконайте schema.sql з лабораторної №2 (db-lab2-electronics/schema.sql).
-- Скрипт лише читає дані: змін у базі не робить.

SET search_path TO electronics_store, public;

-- =====================================================================
-- A. Базова агрегація (одна таблиця)
-- =====================================================================

-- Q1. Загальна статистика каталогу: кількість товарів, сумарний залишок,
--     мінімальна, максимальна та середня ціна.
SELECT COUNT(*)                     AS total_products,
       SUM(stock_quantity)          AS total_units_in_stock,
       MIN(price)                   AS min_price,
       MAX(price)                   AS max_price,
       ROUND(AVG(price), 2)         AS avg_price
FROM products;

-- Q2. Загальна вартість товарних залишків на складі (ціна × кількість).
SELECT SUM(price * stock_quantity) AS stock_value_uah
FROM products;

-- =====================================================================
-- B. Групування (GROUP BY)
-- =====================================================================

-- Q3. Кількість замовлень у кожному статусі.
SELECT status,
       COUNT(*) AS orders_count
FROM customer_orders
GROUP BY status
ORDER BY orders_count DESC, status;

-- Q4. Кількість замовлень і перше/останнє замовлення за способом оплати.
SELECT payment_method,
       COUNT(*)        AS orders_count,
       MIN(created_at) AS first_order_at,
       MAX(created_at) AS last_order_at
FROM customer_orders
GROUP BY payment_method
ORDER BY payment_method;

-- =====================================================================
-- C. Фільтрування груп (HAVING)
-- =====================================================================

-- Q5. Бренди, у яких у каталозі більше одного товару.
SELECT brand,
       COUNT(*)             AS products_count,
       ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY brand
HAVING COUNT(*) > 1
ORDER BY products_count DESC, brand;

-- =====================================================================
-- D. JOIN-запити
-- =====================================================================

-- Q6. INNER JOIN: позиції кожного замовлення з іменем покупця та назвою товару.
SELECT o.order_id,
       a.full_name,
       p.name          AS product_name,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM customer_orders o
INNER JOIN accounts    a  ON a.account_id = o.account_id
INNER JOIN order_items oi ON oi.order_id  = o.order_id
INNER JOIN products    p  ON p.product_id = oi.product_id
ORDER BY o.order_id, p.name;

-- Q7. LEFT JOIN: усі покупці та кількість їхніх замовлень,
--     включно з покупцями, які ще нічого не замовляли (0 замовлень).
SELECT a.account_id,
       a.full_name,
       COUNT(o.order_id) AS orders_count
FROM accounts a
LEFT JOIN customer_orders o ON o.account_id = a.account_id
WHERE a.role = 'buyer'
GROUP BY a.account_id, a.full_name
ORDER BY orders_count DESC, a.account_id;

-- Q8. RIGHT JOIN: усі акаунти та їхні кошики з кількістю позицій.
--     Акаунти без кошика (наприклад, працівник) теж потрапляють у вибірку з NULL.
SELECT a.account_id,
       a.full_name,
       a.role,
       c.cart_id,
       COUNT(ci.product_id) AS cart_positions
FROM carts c
LEFT JOIN cart_items ci ON ci.cart_id = c.cart_id
RIGHT JOIN accounts a   ON a.account_id = c.account_id
GROUP BY a.account_id, a.full_name, a.role, c.cart_id
ORDER BY a.account_id;

-- Q9. FULL JOIN: порівняння «попиту в кошиках» і «фактичних продажів»
--     (оплачені, відправлені, доставлені замовлення) за товарами.
--     Показує і товари, що лежать лише в кошиках, і товари, що лише продавались.
SELECT COALESCE(cart.product_id, sold.product_id) AS product_id,
       cart.units_in_carts,
       sold.units_sold
FROM (SELECT product_id, SUM(quantity) AS units_in_carts
        FROM cart_items
       GROUP BY product_id) cart
FULL JOIN
     (SELECT oi.product_id, SUM(oi.quantity) AS units_sold
        FROM order_items oi
        JOIN customer_orders o ON o.order_id = oi.order_id
       WHERE o.status IN ('paid', 'shipped', 'delivered')
       GROUP BY oi.product_id) sold
  ON sold.product_id = cart.product_id
ORDER BY product_id;

-- Q10. CROSS JOIN: матриця «категорія × статус замовлення» з кількістю
--      проданих одиниць (0 для комбінацій без продажів).
SELECT cat.name AS category,
       st.status,
       COALESCE(SUM(oi.quantity) FILTER (WHERE o.status = st.status), 0) AS units
FROM categories cat
CROSS JOIN (SELECT DISTINCT status FROM customer_orders) st
LEFT JOIN products    p  ON p.category_id = cat.category_id
LEFT JOIN order_items oi ON oi.product_id = p.product_id
LEFT JOIN customer_orders o ON o.order_id = oi.order_id
GROUP BY cat.name, st.status
ORDER BY cat.name, st.status;

-- =====================================================================
-- E. Багатотаблична агрегація
-- =====================================================================

-- Q11. Сума, витрачена кожним покупцем (без скасованих замовлень).
SELECT a.full_name,
       COUNT(DISTINCT o.order_id)        AS orders_count,
       SUM(oi.quantity * oi.unit_price)  AS total_spent
FROM accounts a
JOIN customer_orders o ON o.account_id = a.account_id
JOIN order_items    oi ON oi.order_id  = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY a.full_name
ORDER BY total_spent DESC;

-- Q12. Виторг і продані одиниці за категоріями.
SELECT cat.name                          AS category,
       SUM(oi.quantity)                  AS units_sold,
       SUM(oi.quantity * oi.unit_price)  AS revenue
FROM categories cat
JOIN products    p  ON p.category_id = cat.category_id
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY cat.name
ORDER BY revenue DESC;

-- =====================================================================
-- F. Підзапити
-- =====================================================================

-- Q13. Підзапит у WHERE: товари, ціна яких вища за середню ціну каталогу.
SELECT name, brand, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- Q14. Підзапит у SELECT: для кожного замовлення — його сума та частка
--      від загального виторгу магазину (у відсотках).
SELECT o.order_id,
       o.status,
       (SELECT SUM(oi.quantity * oi.unit_price)
          FROM order_items oi
         WHERE oi.order_id = o.order_id)                       AS order_total,
       ROUND(100.0 *
             (SELECT SUM(oi.quantity * oi.unit_price)
                FROM order_items oi
               WHERE oi.order_id = o.order_id)
             / (SELECT SUM(quantity * unit_price) FROM order_items), 2) AS share_percent
FROM customer_orders o
ORDER BY o.order_id;

-- Q15. Підзапит у HAVING: покупці, чия сума покупок більша
--      за середню суму одного замовлення.
SELECT a.full_name,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM accounts a
JOIN customer_orders o ON o.account_id = a.account_id
JOIN order_items    oi ON oi.order_id  = o.order_id
GROUP BY a.full_name
HAVING SUM(oi.quantity * oi.unit_price) >
       (SELECT AVG(order_sum)
          FROM (SELECT SUM(quantity * unit_price) AS order_sum
                  FROM order_items
                 GROUP BY order_id) per_order)
ORDER BY total_spent DESC;

-- Q16. Підзапит з NOT EXISTS: покупці без жодного замовлення.
SELECT a.full_name, a.email
FROM accounts a
WHERE a.role = 'buyer'
  AND NOT EXISTS (SELECT 1 FROM customer_orders o WHERE o.account_id = a.account_id);
