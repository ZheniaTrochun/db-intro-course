-- Lab 5. Build a separate teaching example from the lab 2 data.
BEGIN;
CREATE SCHEMA norm_demo;
CREATE VIEW norm_demo.source_flat AS
SELECT o.order_id, o.customer_id, o.order_date, o.status, c.first_name, c.last_name, c.email, c.phone, c.created_at,
       oi.order_item_id, oi.product_id, oi.quantity, oi.unit_price, p.category_id, p.supplier_id, p.name AS product_name, p.sku, p.description AS product_description, p.price, p.stock_quantity, ca.name AS category_name, ca.description AS category_description, s.name AS supplier_name, s.email AS supplier_email, s.phone AS supplier_phone
FROM public.orders o
JOIN public.customers c ON c.customer_id = o.customer_id
JOIN public.order_items oi ON oi.order_id = o.order_id
JOIN public.products p ON p.product_id = oi.product_id
JOIN public.categories ca ON ca.category_id = p.category_id
JOIN public.suppliers s ON s.supplier_id = p.supplier_id;

-- UNF: one order per row, with a repeating group of products in JSON.
CREATE TABLE norm_demo.orders_unf AS
SELECT order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at,
       jsonb_agg(jsonb_build_object(
'order_item_id', order_item_id, 'product_id', product_id, 'quantity', quantity, 'unit_price', unit_price, 'category_id', category_id, 'supplier_id', supplier_id, 'product_name', product_name, 'sku', sku, 'product_description', product_description, 'price', price, 'stock_quantity', stock_quantity, 'category_name', category_name, 'category_description', category_description, 'supplier_name', supplier_name, 'supplier_email', supplier_email, 'supplier_phone', supplier_phone
       ) ORDER BY order_item_id) AS items
FROM norm_demo.source_flat
GROUP BY order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at;
ALTER TABLE norm_demo.orders_unf ADD PRIMARY KEY (order_id);
ALTER TABLE norm_demo.orders_unf ALTER COLUMN items SET NOT NULL;

-- Retain facts that cannot appear in an inner join of order lines.
CREATE TABLE norm_demo.extra_customers AS
SELECT c.* FROM public.customers c
WHERE NOT EXISTS (SELECT 1 FROM norm_demo.source_flat f WHERE f.customer_id = c.customer_id);
CREATE TABLE norm_demo.extra_products AS
SELECT p.* FROM public.products p
WHERE NOT EXISTS (SELECT 1 FROM norm_demo.source_flat f WHERE f.product_id = p.product_id);
CREATE TABLE norm_demo.extra_categories AS
SELECT c.* FROM public.categories c
WHERE NOT EXISTS (SELECT 1 FROM norm_demo.source_flat f WHERE f.category_id = c.category_id);
CREATE TABLE norm_demo.extra_suppliers AS
SELECT s.* FROM public.suppliers s
WHERE NOT EXISTS (SELECT 1 FROM norm_demo.source_flat f WHERE f.supplier_id = s.supplier_id);
CREATE TABLE norm_demo.payment_source AS SELECT * FROM public.payments;

SELECT order_id, first_name, jsonb_array_length(items) AS item_count
FROM norm_demo.orders_unf ORDER BY order_id;
SELECT order_id, items FROM norm_demo.orders_unf WHERE order_id = 1;
SELECT (SELECT COUNT(*) FROM norm_demo.extra_customers) AS extra_customers,
       (SELECT COUNT(*) FROM norm_demo.extra_products) AS extra_products,
       (SELECT COUNT(*) FROM norm_demo.payment_source) AS payments_preserved;
COMMIT;
