-- Lab 4: auto parts shop. Read-only queries.

-- M1 - Paid order value by customer (including zero)
SELECT c.customer_id, c.first_name, c.last_name,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS paid_order_value
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
    AND o.status IN ('confirmed', 'completed')
    AND EXISTS (SELECT 1 FROM payments pay
                WHERE pay.order_id = o.order_id AND pay.status = 'successful')
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY c.customer_id;

-- M2 - Paid order value and units by category (including zero)
SELECT c.name AS category,
       COALESCE(SUM(s.quantity), 0) AS units_sold,
       COALESCE(SUM(s.line_total), 0) AS sales_total
FROM categories c
LEFT JOIN products p ON p.category_id = c.category_id
LEFT JOIN (
    SELECT oi.product_id, oi.quantity, oi.quantity * oi.unit_price AS line_total
    FROM order_items oi JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status IN ('confirmed', 'completed')
      AND EXISTS (SELECT 1 FROM payments pay
                  WHERE pay.order_id = o.order_id AND pay.status = 'successful')
) s ON s.product_id = p.product_id
GROUP BY c.category_id, c.name ORDER BY c.category_id;
