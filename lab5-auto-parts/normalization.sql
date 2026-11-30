-- 2NF: remove partial dependencies on order_id and product_id.
BEGIN;
CREATE TABLE norm_demo.orders_2nf AS
SELECT DISTINCT order_id, customer_id, order_date, status,
       first_name, last_name, email, phone, created_at
FROM norm_demo.orders_1nf;
ALTER TABLE norm_demo.orders_2nf ADD PRIMARY KEY (order_id);

CREATE TABLE norm_demo.products_2nf AS
SELECT DISTINCT product_id, category_id, supplier_id, product_name, sku,
       product_description, price, stock_quantity, category_name,
       category_description, supplier_name, supplier_email, supplier_phone
FROM norm_demo.orders_1nf;
ALTER TABLE norm_demo.products_2nf ADD PRIMARY KEY (product_id);
ALTER TABLE norm_demo.products_2nf ALTER COLUMN sku SET NOT NULL;
ALTER TABLE norm_demo.products_2nf ADD UNIQUE (sku);

CREATE TABLE norm_demo.items_2nf AS
SELECT order_item_id, order_id, product_id, quantity, unit_price
FROM norm_demo.orders_1nf;
ALTER TABLE norm_demo.items_2nf ADD PRIMARY KEY (order_item_id);
ALTER TABLE norm_demo.items_2nf ALTER COLUMN order_id SET NOT NULL;
ALTER TABLE norm_demo.items_2nf ALTER COLUMN product_id SET NOT NULL;
ALTER TABLE norm_demo.items_2nf ADD UNIQUE (order_id, product_id);
ALTER TABLE norm_demo.items_2nf ADD FOREIGN KEY (order_id) REFERENCES norm_demo.orders_2nf(order_id);
ALTER TABLE norm_demo.items_2nf ADD FOREIGN KEY (product_id) REFERENCES norm_demo.products_2nf(product_id);

SELECT 'orders_2nf' AS stage, COUNT(*) AS row_count FROM norm_demo.orders_2nf
UNION ALL SELECT 'products_2nf', COUNT(*) FROM norm_demo.products_2nf
UNION ALL SELECT 'items_2nf', COUNT(*) FROM norm_demo.items_2nf;

-- 3NF: remove transitive dependencies by separating master data.
-- The final CREATE TABLE definitions and migration are in schema.sql and data.sql.
CREATE VIEW norm_demo.customers_3nf AS
SELECT DISTINCT customer_id, first_name, last_name, email, phone, created_at
FROM norm_demo.orders_2nf
UNION ALL SELECT * FROM norm_demo.extra_customers;

CREATE VIEW norm_demo.categories_3nf AS
SELECT DISTINCT category_id, category_name AS name, category_description AS description
FROM norm_demo.products_2nf
UNION ALL SELECT * FROM norm_demo.extra_categories;

CREATE VIEW norm_demo.suppliers_3nf AS
SELECT DISTINCT supplier_id, supplier_name AS name, supplier_email AS email, supplier_phone AS phone
FROM norm_demo.products_2nf
UNION ALL SELECT * FROM norm_demo.extra_suppliers;

CREATE VIEW norm_demo.products_3nf AS
SELECT product_id, category_id, supplier_id, product_name AS name, sku,
       product_description AS description, price, stock_quantity
FROM norm_demo.products_2nf
UNION ALL SELECT * FROM norm_demo.extra_products;

CREATE VIEW norm_demo.orders_3nf AS
SELECT order_id, customer_id, order_date, status FROM norm_demo.orders_2nf;

SELECT 'customers_3nf' AS stage, COUNT(*) AS row_count FROM norm_demo.customers_3nf
UNION ALL SELECT 'categories_3nf', COUNT(*) FROM norm_demo.categories_3nf
UNION ALL SELECT 'suppliers_3nf', COUNT(*) FROM norm_demo.suppliers_3nf
UNION ALL SELECT 'products_3nf', COUNT(*) FROM norm_demo.products_3nf
UNION ALL SELECT 'orders_3nf', COUNT(*) FROM norm_demo.orders_3nf;
COMMIT;
