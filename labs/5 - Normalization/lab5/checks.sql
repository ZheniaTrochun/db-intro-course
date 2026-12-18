-- Перевірка нормалізованої схеми.
-- 1. Порахувати записи в кожній таблиці

SELECT table_name, row_count
FROM (
    SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
    UNION ALL SELECT 'prefectures', COUNT(*) FROM prefectures
    UNION ALL SELECT 'regions', COUNT(*) FROM regions
    UNION ALL SELECT 'producers', COUNT(*) FROM producers
    UNION ALL SELECT 'products', COUNT(*) FROM products
    UNION ALL SELECT 'flavors', COUNT(*) FROM flavors
    UNION ALL SELECT 'product_flavors', COUNT(*) FROM product_flavors
    UNION ALL SELECT 'postal_codes', COUNT(*) FROM postal_codes
    UNION ALL SELECT 'orders', COUNT(*) FROM orders
    UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
    UNION ALL SELECT 'payments', COUNT(*) FROM payments
    UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
    UNION ALL SELECT 'suppliers', COUNT(*) FROM suppliers
    UNION ALL SELECT 'shipments', COUNT(*) FROM shipments
    UNION ALL SELECT 'shipment_items', COUNT(*) FROM shipment_items
) AS totals
ORDER BY table_name;

-- 2. Знайти замовлення, у яких сума платежу відрізняється від вартості позицій.
SELECT p.order_id, p.amount, SUM(oi.quantity * oi.unit_price) AS items_total
FROM payments AS p
LEFT JOIN order_items AS oi ON oi.order_id = p.order_id
GROUP BY p.order_id, p.amount
HAVING p.amount <> COALESCE(SUM(oi.quantity * oi.unit_price), 0)
ORDER BY p.order_id;

-- 3. Вивести виробника, регіон, префектуру та смакові ноти кожного чаю.
SELECT pr.sku, pr.name, m.name AS producer_name, r.name AS producer_region,
       pf.name AS region_prefecture,
       STRING_AGG(f.name, ', ' ORDER BY f.name) AS flavors
FROM products AS pr
JOIN producers AS m ON m.producer_id = pr.producer_id
JOIN regions AS r ON r.region_id = m.region_id
JOIN prefectures AS pf ON pf.prefecture_id = r.prefecture_id
LEFT JOIN product_flavors AS pfl ON pfl.product_id = pr.product_id
LEFT JOIN flavors AS f ON f.flavor_id = pfl.flavor_id
GROUP BY pr.product_id, pr.sku, pr.name, m.name, r.name, pf.name
ORDER BY pr.sku;

-- 4. Підрахувати кількість проданих упаковок і виручку за виробниками для завершених оплат.
SELECT m.name AS producer_name, SUM(oi.quantity) AS units_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue_uah
FROM order_items AS oi
JOIN payments AS p ON p.order_id = oi.order_id
JOIN products AS pr ON pr.product_id = oi.product_id
JOIN producers AS m ON m.producer_id = pr.producer_id
WHERE p.status = 'completed'
GROUP BY m.name
ORDER BY revenue_uah DESC, m.name;

-- 5. Вивести місто доставки та оплату кожного замовлення з платежем.
SELECT o.order_id, pc.city AS delivery_city, c.full_name, p.method,
       p.status AS payment_status, p.amount AS payment_uah
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN postal_codes AS pc ON pc.postal_code = o.delivery_postal_code
JOIN payments AS p ON p.order_id = o.order_id
ORDER BY o.order_id;
