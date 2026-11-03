-- Verify complete data preservation and integrity constraints.
BEGIN;
CREATE TEMP TABLE lab5_checks (test_no integer, test_name text, ok boolean) ON COMMIT DROP;
INSERT INTO lab5_checks VALUES
(1, 'customers: all rows match', NOT EXISTS ((SELECT * FROM public.customers EXCEPT ALL SELECT * FROM norm_final.customers) UNION ALL (SELECT * FROM norm_final.customers EXCEPT ALL SELECT * FROM public.customers))),
(2, 'categories: all rows match', NOT EXISTS ((SELECT * FROM public.categories EXCEPT ALL SELECT * FROM norm_final.categories) UNION ALL (SELECT * FROM norm_final.categories EXCEPT ALL SELECT * FROM public.categories))),
(3, 'suppliers: all rows match', NOT EXISTS ((SELECT * FROM public.suppliers EXCEPT ALL SELECT * FROM norm_final.suppliers) UNION ALL (SELECT * FROM norm_final.suppliers EXCEPT ALL SELECT * FROM public.suppliers))),
(4, 'products: all rows match', NOT EXISTS ((SELECT * FROM public.products EXCEPT ALL SELECT * FROM norm_final.products) UNION ALL (SELECT * FROM norm_final.products EXCEPT ALL SELECT * FROM public.products))),
(5, 'orders: all rows match', NOT EXISTS ((SELECT * FROM public.orders EXCEPT ALL SELECT * FROM norm_final.orders) UNION ALL (SELECT * FROM norm_final.orders EXCEPT ALL SELECT * FROM public.orders))),
(6, 'order_items: all rows match', NOT EXISTS ((SELECT * FROM public.order_items EXCEPT ALL SELECT * FROM norm_final.order_items) UNION ALL (SELECT * FROM norm_final.order_items EXCEPT ALL SELECT * FROM public.order_items))),
(7, 'payments: all rows match', NOT EXISTS ((SELECT * FROM public.payments EXCEPT ALL SELECT * FROM norm_final.payments) UNION ALL (SELECT * FROM norm_final.payments EXCEPT ALL SELECT * FROM public.payments))),
(8, 'UNF contains five orders', (SELECT COUNT(*) FROM norm_demo.orders_unf) = 5),
(9, '1NF preserves all line data', NOT EXISTS ((SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone FROM norm_demo.orders_1nf EXCEPT ALL SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone FROM norm_demo.source_flat) UNION ALL (SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone FROM norm_demo.source_flat EXCEPT ALL SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone FROM norm_demo.orders_1nf))),
(10, '2NF has 5 orders, 9 products, 10 lines', (SELECT COUNT(*) FROM norm_demo.orders_2nf) = 5 AND (SELECT COUNT(*) FROM norm_demo.products_2nf) = 9 AND (SELECT COUNT(*) FROM norm_demo.items_2nf) = 10),
(11, 'Lossless join of final tables', NOT EXISTS ((SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone FROM norm_demo.orders_1nf EXCEPT ALL SELECT o.order_id, o.customer_id, o.order_date, o.status, c.first_name, c.last_name, c.email, c.phone, c.created_at,
       oi.order_item_id, oi.product_id, oi.quantity, oi.unit_price, p.category_id, p.supplier_id, p.name AS product_name, p.sku, p.description AS product_description, p.price, p.stock_quantity, ca.name AS category_name, ca.description AS category_description, s.name AS supplier_name, s.email AS supplier_email, s.phone AS supplier_phone
FROM norm_final.orders o
JOIN norm_final.customers c ON c.customer_id = o.customer_id
JOIN norm_final.order_items oi ON oi.order_id = o.order_id
JOIN norm_final.products p ON p.product_id = oi.product_id
JOIN norm_final.categories ca ON ca.category_id = p.category_id
JOIN norm_final.suppliers s ON s.supplier_id = p.supplier_id) UNION ALL (SELECT o.order_id, o.customer_id, o.order_date, o.status, c.first_name, c.last_name, c.email, c.phone, c.created_at,
       oi.order_item_id, oi.product_id, oi.quantity, oi.unit_price, p.category_id, p.supplier_id, p.name AS product_name, p.sku, p.description AS product_description, p.price, p.stock_quantity, ca.name AS category_name, ca.description AS category_description, s.name AS supplier_name, s.email AS supplier_email, s.phone AS supplier_phone
FROM norm_final.orders o
JOIN norm_final.customers c ON c.customer_id = o.customer_id
JOIN norm_final.order_items oi ON oi.order_id = o.order_id
JOIN norm_final.products p ON p.product_id = oi.product_id
JOIN norm_final.categories ca ON ca.category_id = p.category_id
JOIN norm_final.suppliers s ON s.supplier_id = p.supplier_id EXCEPT ALL SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone FROM norm_demo.orders_1nf))),
(12, 'Customer without orders preserved', EXISTS (SELECT 1 FROM norm_final.customers WHERE customer_id = 5)),
(13, 'Unordered product preserved', EXISTS (SELECT 1 FROM norm_final.products WHERE product_id = 8)),
(14, 'Historical price preserved', (SELECT unit_price FROM norm_final.order_items WHERE order_id = 1 AND product_id = 3) = 400 AND (SELECT price FROM norm_final.products WHERE product_id = 3) = 500),
(15, 'Successful payments total 8350', (SELECT SUM(amount) FROM norm_final.payments WHERE status = 'successful') = 8350),
(16, 'No negative stock', NOT EXISTS (SELECT 1 FROM norm_final.products WHERE stock_quantity < 0)),
(17, 'No empty orders', NOT EXISTS (SELECT 1 FROM norm_final.orders o WHERE NOT EXISTS (SELECT 1 FROM norm_final.order_items i WHERE i.order_id = o.order_id)));

DO $$
BEGIN
    BEGIN
        INSERT INTO norm_final.customers (customer_id,first_name,last_name,email) VALUES (1,'Demo','Test','norm-pk@example.com');
        INSERT INTO lab5_checks VALUES (18, 'PK rejects duplicate', false);
    EXCEPTION WHEN unique_violation THEN
        INSERT INTO lab5_checks VALUES (18, 'PK rejects duplicate', true);
    END;
    BEGIN
        INSERT INTO norm_final.orders (customer_id) VALUES (999999);
        INSERT INTO lab5_checks VALUES (19, 'FK rejects missing customer', false);
    EXCEPTION WHEN foreign_key_violation THEN
        INSERT INTO lab5_checks VALUES (19, 'FK rejects missing customer', true);
    END;
    BEGIN
        UPDATE norm_final.products SET price = -1 WHERE product_id = 1;
        INSERT INTO lab5_checks VALUES (20, 'CHECK rejects negative price', false);
    EXCEPTION WHEN check_violation THEN
        INSERT INTO lab5_checks VALUES (20, 'CHECK rejects negative price', true);
    END;
    BEGIN
        INSERT INTO norm_final.order_items (order_id,product_id,quantity,unit_price) VALUES (1,1,1,750);
        INSERT INTO lab5_checks VALUES (21, 'UNIQUE rejects duplicate order/product', false);
    EXCEPTION WHEN unique_violation THEN
        INSERT INTO lab5_checks VALUES (21, 'UNIQUE rejects duplicate order/product', true);
    END;
END $$;
SELECT test_no, test_name, CASE WHEN ok THEN 'PASS' ELSE 'FAIL' END AS result
FROM lab5_checks ORDER BY test_no;
SELECT COUNT(*) FILTER (WHERE ok) AS passed_tests, COUNT(*) AS total_tests FROM lab5_checks;
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM lab5_checks WHERE ok IS DISTINCT FROM true) THEN
        RAISE EXCEPTION 'Normalization verification failed';
    END IF;
END $$;
ROLLBACK;
