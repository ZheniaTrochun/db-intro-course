-- Migrate the decomposed data and preserved independent records.
BEGIN;
INSERT INTO norm_final.customers SELECT * FROM norm_demo.customers_3nf;
INSERT INTO norm_final.categories SELECT * FROM norm_demo.categories_3nf;
INSERT INTO norm_final.suppliers SELECT * FROM norm_demo.suppliers_3nf;
INSERT INTO norm_final.products SELECT * FROM norm_demo.products_3nf;
INSERT INTO norm_final.orders SELECT * FROM norm_demo.orders_3nf;
INSERT INTO norm_final.order_items SELECT * FROM norm_demo.items_2nf;
INSERT INTO norm_final.payments SELECT * FROM norm_demo.payment_source;

-- Synchronize identity sequences after inserting existing IDs.
SELECT setval(pg_get_serial_sequence('norm_final.customers', 'customer_id'),
              (SELECT MAX(customer_id) FROM norm_final.customers));
SELECT setval(pg_get_serial_sequence('norm_final.categories', 'category_id'),
              (SELECT MAX(category_id) FROM norm_final.categories));
SELECT setval(pg_get_serial_sequence('norm_final.suppliers', 'supplier_id'),
              (SELECT MAX(supplier_id) FROM norm_final.suppliers));
SELECT setval(pg_get_serial_sequence('norm_final.products', 'product_id'),
              (SELECT MAX(product_id) FROM norm_final.products));
SELECT setval(pg_get_serial_sequence('norm_final.orders', 'order_id'),
              (SELECT MAX(order_id) FROM norm_final.orders));
SELECT setval(pg_get_serial_sequence('norm_final.order_items', 'order_item_id'),
              (SELECT MAX(order_item_id) FROM norm_final.order_items));
SELECT setval(pg_get_serial_sequence('norm_final.payments', 'payment_id'),
              (SELECT MAX(payment_id) FROM norm_final.payments));

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM norm_final.customers
UNION ALL SELECT 'categories' , COUNT(*)  FROM norm_final.categories
UNION ALL SELECT 'suppliers' , COUNT(*)  FROM norm_final.suppliers
UNION ALL SELECT 'products' , COUNT(*)  FROM norm_final.products
UNION ALL SELECT 'orders' , COUNT(*)  FROM norm_final.orders
UNION ALL SELECT 'order_items' , COUNT(*)  FROM norm_final.order_items
UNION ALL SELECT 'payments' , COUNT(*)  FROM norm_final.payments;
COMMIT;
