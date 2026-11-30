-- Verification of the migrated Lab 6 database with the original sample data.
-- This file only reads the database and can be run repeatedly.
BEGIN READ ONLY;

SELECT p.product_id, p.name, p.is_active, d.description
FROM norm_final.products p
JOIN norm_final.product_details d USING (product_id)
ORDER BY p.product_id;

SELECT migration_name, finished_at IS NOT NULL AS finished,
       rolled_back_at IS NULL AS not_rolled_back
FROM norm_final._prisma_migrations
ORDER BY migration_name;

WITH checks(test_no, test_name, passed) AS (
    VALUES
    (1, '8 business tables', (SELECT COUNT(*) = 8 FROM information_schema.tables
        WHERE table_schema = 'norm_final' AND table_type = 'BASE TABLE'
          AND table_name <> '_prisma_migrations')),
    (2, '4 completed migrations', (SELECT COUNT(*) = 4 AND
        COUNT(*) FILTER (WHERE finished_at IS NOT NULL AND rolled_back_at IS NULL) = 4
        FROM norm_final._prisma_migrations)),
    (3, '5 customers', (SELECT COUNT(*) = 5 FROM norm_final.customers)),
    (4, '5 categories', (SELECT COUNT(*) = 5 FROM norm_final.categories)),
    (5, '5 suppliers', (SELECT COUNT(*) = 5 FROM norm_final.suppliers)),
    (6, '10 products', (SELECT COUNT(*) = 10 FROM norm_final.products)),
    (7, '5 orders', (SELECT COUNT(*) = 5 FROM norm_final.orders)),
    (8, '10 order items', (SELECT COUNT(*) = 10 FROM norm_final.order_items)),
    (9, '6 payments', (SELECT COUNT(*) = 6 FROM norm_final.payments)),
    (10, '10 product details', (SELECT COUNT(*) = 10 FROM norm_final.product_details)),
    (11, 'All products active', (SELECT COUNT(*) = 10 FROM norm_final.products WHERE is_active)),
    (12, 'Old description column removed', (SELECT COUNT(*) = 0 FROM information_schema.columns
        WHERE table_schema = 'norm_final' AND table_name = 'products' AND column_name = 'description')),
    (13, 'Every product has details', NOT EXISTS (SELECT 1 FROM norm_final.products p
        LEFT JOIN norm_final.product_details d USING (product_id) WHERE d.product_id IS NULL)),
    (14, 'Successful payments total 8350', (SELECT SUM(amount) = 8350 FROM norm_final.payments WHERE status = 'successful')),
    (15, 'Historical price 400, current price 500', EXISTS (SELECT 1 FROM norm_final.order_items i
        JOIN norm_final.products p USING (product_id) WHERE i.order_id = 1 AND p.product_id = 3
        AND i.unit_price = 400 AND p.price = 500)),
    (16, '8 original CHECK constraints', (SELECT COUNT(*) = 8 FROM pg_constraint c
        JOIN pg_namespace n ON n.oid = c.connamespace WHERE n.nspname = 'norm_final'
        AND c.contype = 'c' AND c.convalidated AND c.conname IN (
            'order_items_quantity_check', 'order_items_unit_price_check', 'orders_status_check',
            'payments_amount_check', 'payments_method_check', 'payments_status_check',
            'products_price_check', 'products_stock_quantity_check'))),
    (17, 'Details foreign key with cascade', EXISTS (SELECT 1 FROM pg_constraint c
        WHERE c.contype = 'f' AND c.convalidated AND c.confdeltype = 'c'
        AND c.conrelid = 'norm_final.product_details'::regclass
        AND c.confrelid = 'norm_final.products'::regclass)),
    (18, 'No leftover test product', NOT EXISTS (SELECT 1 FROM norm_final.products WHERE sku = 'LAB6-TEST'))
)
SELECT test_no, test_name, CASE WHEN passed THEN 'PASS' ELSE 'FAIL' END AS result,
       COUNT(*) FILTER (WHERE passed) OVER () AS passed_tests
FROM checks ORDER BY test_no;

COMMIT;
