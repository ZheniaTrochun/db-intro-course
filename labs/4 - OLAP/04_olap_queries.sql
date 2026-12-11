-- БЛОК 1. Агрегаційні функції, GROUP BY та HAVING

-- Запит 1.1
SELECT 
    COUNT(*) AS total_products,
    SUM(stock_quantity) AS total_items_in_stock,
    ROUND(AVG(price)::numeric, 2) AS avg_product_price,
    MIN(price) AS min_product_price,
    MAX(price) AS max_product_price
FROM products;

-- Запит 1.2
SELECT 
    status,
    COUNT(*) AS orders_count,
    MIN(order_date) AS earliest_order,
    MAX(order_date) AS latest_order
FROM orders
GROUP BY status
ORDER BY orders_count DESC;

-- Запит 1.3
SELECT 
    DATE_TRUNC('month', order_date)::date AS order_month,
    COUNT(*) AS total_orders
FROM orders
WHERE status <> 'Скасовано'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;

-- Запит 1.4
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT o.order_id) AS active_orders_count,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status <> 'Скасовано'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(oi.quantity * oi.unit_price) > 5000
ORDER BY total_spent DESC;

-- БЛОК 2. Запити з різними типами JOIN

-- Запит 2.1
SELECT 
    o.order_id,
    o.order_date,
    o.status,
    c.first_name || ' ' || c.last_name AS customer_full_name,
    p.name AS product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_id, p.name;

-- Запит 2.2
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_orders ASC, c.last_name;

-- Запит 2.3
SELECT 
    cat.category_id,
    cat.category_name,
    p.product_id,
    p.name AS product_name,
    p.price,
    p.stock_quantity
FROM products p
FULL JOIN categories cat ON p.category_id = cat.category_id
ORDER BY cat.category_name, p.name;

-- БЛОК 3. Запити з підзапитами

-- Запит 3.1
SELECT 
    product_id,
    name,
    price,
    stock_quantity
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;

-- Запит 3.2
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COALESCE((
        SELECT SUM(oi.quantity * oi.unit_price)
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        WHERE o.customer_id = c.customer_id
          AND o.status <> 'Скасовано'
    ), 0) AS total_spent
FROM customers c
ORDER BY total_spent DESC;

-- Запит 3.3
SELECT 
    cat.category_id,
    cat.category_name,
    SUM(oi.quantity * oi.unit_price) AS category_revenue
FROM categories cat
JOIN products p ON cat.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status <> 'Скасовано'
GROUP BY cat.category_id, cat.category_name
HAVING SUM(oi.quantity * oi.unit_price) > (
    SELECT AVG(cat_totals.rev)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS rev
        FROM products p2
        JOIN order_items oi2 ON p2.product_id = oi2.product_id
        JOIN orders o2 ON oi2.order_id = o2.order_id
        WHERE o2.status <> 'Скасовано'
        GROUP BY p2.category_id
    ) AS cat_totals
)
ORDER BY category_revenue DESC;
