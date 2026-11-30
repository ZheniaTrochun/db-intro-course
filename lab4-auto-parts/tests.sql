-- Read-only checks for the original 46 records from lab 2.
-- Each row should be PASS; final column should be 17.
WITH checks AS (
    SELECT 1 AS test_no, 'A1 product count' AS test_name, CASE WHEN (SELECT COUNT(*) FROM products) = 10 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 2 AS test_no, 'A2 price statistics' AS test_name, CASE WHEN (SELECT ROUND(AVG(price),2) = 912 AND MIN(price) = 250 AND MAX(price) = 2400 FROM products) THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 3 AS test_no, 'A3 successful payments' AS test_name, CASE WHEN (SELECT SUM(amount) FROM payments WHERE status = 'successful') = 8350 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 4 AS test_no, 'A4 status groups' AS test_name, CASE WHEN (SELECT COUNT(*) FROM orders WHERE status = 'completed') = 2 AND (SELECT COUNT(DISTINCT status) FROM orders) = 4 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 5 AS test_no, 'A5 category average' AS test_name, CASE WHEN (SELECT AVG(price) FROM products WHERE category_id = 1) = 975 AND (SELECT AVG(price) FROM products WHERE category_id = 3) = 1525 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 6 AS test_no, 'A6 multiple orders' AS test_name, CASE WHEN (SELECT COUNT(*) FROM (SELECT customer_id FROM orders GROUP BY customer_id HAVING COUNT(*) > 1) t) = 1 AND (SELECT COUNT(*) FROM orders WHERE customer_id = 1) = 2 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 7 AS test_no, 'J1 inner join' AS test_name, CASE WHEN (SELECT COUNT(*) FROM products p INNER JOIN categories c ON p.category_id = c.category_id) = 10 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 8 AS test_no, 'J2 left join' AS test_name, CASE WHEN (SELECT COUNT(*) FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id) = 6 AND (SELECT COUNT(*) FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id WHERE o.order_id IS NULL) = 1 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 9 AS test_no, 'J3 right join' AS test_name, CASE WHEN (SELECT COUNT(*) FROM order_items oi RIGHT JOIN products p ON oi.product_id = p.product_id) = 11 AND (SELECT COUNT(*) FROM order_items oi RIGHT JOIN products p ON oi.product_id = p.product_id WHERE oi.order_id IS NULL) = 1 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 10 AS test_no, 'J4 full join' AS test_name, CASE WHEN (SELECT COUNT(*) FROM (SELECT product_id FROM products WHERE stock_quantity <= 4) s FULL JOIN (SELECT DISTINCT product_id FROM order_items) d ON s.product_id = d.product_id) = 10 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 11 AS test_no, 'J5 cross join' AS test_name, CASE WHEN (SELECT COUNT(*) FROM categories CROSS JOIN suppliers) = 25 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 12 AS test_no, 'S1 above average' AS test_name, CASE WHEN (SELECT COUNT(*) FROM products WHERE price > (SELECT AVG(price) FROM products)) = 3 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 13 AS test_no, 'S2 order counts' AS test_name, CASE WHEN (SELECT COUNT(*) FROM orders WHERE customer_id = 1) = 2 AND (SELECT COUNT(*) FROM orders WHERE customer_id = 5) = 0 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 14 AS test_no, 'S3 above average categories' AS test_name, CASE WHEN (SELECT COUNT(*) FROM (SELECT category_id FROM products GROUP BY category_id HAVING AVG(price) > (SELECT AVG(price) FROM products)) t) = 3 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 15 AS test_no, 'M1 paid order value' AS test_name, CASE WHEN (SELECT SUM(oi.quantity * oi.unit_price) FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.customer_id = 1 AND o.status IN ('confirmed','completed') AND EXISTS (SELECT 1 FROM payments pay WHERE pay.order_id = o.order_id AND pay.status = 'successful')) = 5600 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 16 AS test_no, 'M2 paid category sales' AS test_name, CASE WHEN (SELECT SUM(oi.quantity * oi.unit_price) FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id WHERE p.category_id = 1 AND o.status IN ('confirmed','completed') AND EXISTS (SELECT 1 FROM payments pay WHERE pay.order_id = o.order_id AND pay.status = 'successful')) = 3900 THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
    SELECT 17 AS test_no, 'Initial data counts' AS test_name, CASE WHEN (SELECT COUNT(*) FROM customers) = 5 AND (SELECT COUNT(*) FROM categories) = 5 AND (SELECT COUNT(*) FROM suppliers) = 5 AND (SELECT COUNT(*) FROM products) = 10 AND (SELECT COUNT(*) FROM orders) = 5 AND (SELECT COUNT(*) FROM order_items) = 10 AND (SELECT COUNT(*) FROM payments) = 6 THEN 'PASS' ELSE 'FAIL' END AS result
)
SELECT test_no, test_name, result, SUM(CASE WHEN result = 'PASS' THEN 1 ELSE 0 END) OVER () AS passed_tests
FROM checks ORDER BY test_no;
