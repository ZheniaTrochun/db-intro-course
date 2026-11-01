-- Lab 4: auto parts shop. Read-only queries.

-- J1 - Products with categories (INNER JOIN)
SELECT p.product_id, p.name AS product, c.name AS category
FROM products p INNER JOIN categories c ON p.category_id = c.category_id
ORDER BY p.product_id;

-- J2 - All customers and their orders (LEFT JOIN)
SELECT c.customer_id, c.first_name, o.order_id, o.status
FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;

-- J3 - All products, including unordered ones (RIGHT JOIN)
SELECT p.product_id, p.name AS product, oi.order_id
FROM order_items oi RIGHT JOIN products p ON oi.product_id = p.product_id
ORDER BY p.product_id, oi.order_id;

-- J4 - Low-stock products and products ever ordered (FULL JOIN)
SELECT COALESCE(s.product_id, d.product_id) AS product_id,
       COALESCE(s.name, d.name) AS product,
       CASE WHEN s.product_id IS NOT NULL THEN 'yes' ELSE 'no' END AS low_stock,
       CASE WHEN d.product_id IS NOT NULL THEN 'yes' ELSE 'no' END AS ever_ordered
FROM (SELECT product_id, name FROM products WHERE stock_quantity <= 4) s
FULL JOIN (SELECT DISTINCT p.product_id, p.name FROM products p
           JOIN order_items oi ON p.product_id = oi.product_id) d
ON s.product_id = d.product_id
ORDER BY product_id;

-- J5 - Possible category/supplier combinations (CROSS JOIN)
SELECT c.name AS category, s.name AS supplier
FROM categories c CROSS JOIN suppliers s
ORDER BY c.category_id, s.supplier_id;
