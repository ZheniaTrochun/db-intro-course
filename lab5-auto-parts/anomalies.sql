-- Expand repeating groups into atomic columns (1NF).
BEGIN;
CREATE TABLE norm_demo.orders_1nf AS
SELECT u.order_id, u.customer_id, u.order_date, u.status, u.first_name, u.last_name, u.email, u.phone, u.created_at,
       i.*
FROM norm_demo.orders_unf u
CROSS JOIN LATERAL jsonb_to_recordset(u.items) AS i(
    order_item_id integer, product_id integer, quantity integer, unit_price numeric(12,2), category_id integer, supplier_id integer, product_name varchar(150), sku varchar(50), product_description text, price numeric(12,2), stock_quantity integer, category_name varchar(100), category_description text, supplier_name varchar(120), supplier_email varchar(150), supplier_phone varchar(30)
);
ALTER TABLE norm_demo.orders_1nf ADD PRIMARY KEY (order_id, product_id);
ALTER TABLE norm_demo.orders_1nf ALTER COLUMN order_item_id SET NOT NULL;
ALTER TABLE norm_demo.orders_1nf ADD UNIQUE (order_item_id);
SELECT order_id, product_id, first_name, product_name, quantity, unit_price
FROM norm_demo.orders_1nf ORDER BY order_id, product_id;
COMMIT;

-- INSERT anomaly: a customer cannot be stored without an order and product.
BEGIN;
DO $$
BEGIN
    BEGIN
        INSERT INTO norm_demo.orders_1nf (customer_id, first_name)
        VALUES (999, 'Demo');
        RAISE EXCEPTION 'Expected INSERT to fail';
    EXCEPTION WHEN not_null_violation THEN
        RAISE NOTICE 'PASS: customer without order cannot be inserted';
    END;
END $$;
SELECT COUNT(*) AS inserted_customer_rows FROM norm_demo.orders_1nf WHERE customer_id = 999;
ROLLBACK;

-- UPDATE anomaly: modifying one row leaves inconsistent phone numbers.
BEGIN;
SELECT order_id, product_id, phone FROM norm_demo.orders_1nf
WHERE customer_id = 1 ORDER BY order_id, product_id;
UPDATE norm_demo.orders_1nf SET phone = '+380000009999'
WHERE order_id = 1 AND product_id = 1;
SELECT customer_id, COUNT(DISTINCT phone) AS different_phones
FROM norm_demo.orders_1nf WHERE customer_id = 1 GROUP BY customer_id;
ROLLBACK;

-- DELETE anomaly: deleting the only order of customer 2 loses her details.
BEGIN;
SELECT COUNT(*) AS customer_rows_before FROM norm_demo.orders_1nf WHERE customer_id = 2;
DELETE FROM norm_demo.orders_1nf WHERE order_id = 2;
SELECT COUNT(*) AS customer_rows_after FROM norm_demo.orders_1nf WHERE customer_id = 2;
ROLLBACK;
SELECT COUNT(*) AS restored_rows FROM norm_demo.orders_1nf;
