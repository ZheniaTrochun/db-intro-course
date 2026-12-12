-- Перевірка нормалізованої схеми (запускати після migrate_to_3nf.sql або schema_3nf.sql)
SET search_path TO electronics_store, public;

-- 1. Кількість рядків у кожній таблиці
SELECT 'accounts' AS table_name, COUNT(*) AS row_count FROM accounts
UNION ALL SELECT 'attributes', COUNT(*) FROM attributes
UNION ALL SELECT 'brands', COUNT(*) FROM brands
UNION ALL SELECT 'carts', COUNT(*) FROM carts
UNION ALL SELECT 'cart_items', COUNT(*) FROM cart_items
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'characteristics', COUNT(*) FROM characteristics
UNION ALL SELECT 'customer_orders', COUNT(*) FROM customer_orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'product_characteristics', COUNT(*) FROM product_characteristics
UNION ALL SELECT 'products', COUNT(*) FROM products
ORDER BY table_name;

-- 2. Каталог із брендом через JOIN (раніше brand був текстовим стовпцем products)
SELECT p.product_id, b.name AS brand, p.model, c.name AS category, p.price
FROM products p
JOIN brands b     ON b.brand_id = p.brand_id
JOIN categories c ON c.category_id = p.category_id
ORDER BY p.product_id;

-- 3. Характеристики товарів: назва й одиниця беруться з довідника attributes
SELECT p.model, a.name AS attribute, pc.value, a.unit
FROM product_characteristics pc
JOIN products p        ON p.product_id = pc.product_id
JOIN characteristics ch ON ch.characteristic_id = pc.characteristic_id
JOIN attributes a      ON a.attribute_id = ch.attribute_id
ORDER BY p.product_id, a.name;

-- 4. Запит Q5 з лабораторної №4, переписаний під нову схему
SELECT b.name AS brand, COUNT(*) AS products_count, ROUND(AVG(p.price), 2) AS avg_price
FROM products p
JOIN brands b ON b.brand_id = p.brand_id
GROUP BY b.name
HAVING COUNT(*) > 1;

-- 5. Перевірка обмежень цілісності (кожна команда має завершитися помилкою)
\set ON_ERROR_STOP off
-- неіснуючий бренд -> порушення FK
INSERT INTO products (category_id, brand_id, name, model, price) VALUES (1, 999, 'Тест', 'X', 100);
-- повтор пари бренд+модель -> порушення UNIQUE
INSERT INTO products (category_id, brand_id, name, model, price) VALUES (1, 1, 'Дубль', 'iPhone 16', 100);
-- характеристика з тією самою назвою вдруге -> порушення UNIQUE у attributes
INSERT INTO attributes (name, value_type, unit) VALUES ('Оперативна пам’ять', 'number', 'МБ');
-- видалення бренду, що використовується -> RESTRICT
DELETE FROM brands WHERE name = 'Apple';
