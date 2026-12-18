-- SQL-еквівалент scripts/verify.js для перевірки міграцій без Node.js (psql / pgAdmin)
SET search_path TO electronics_store, public;

-- 1. Нова таблиця reviews
INSERT INTO reviews (product_id, account_id, rating, comment)
VALUES (2, 1, 5, 'Чудовий смартфон, швидка доставка')
ON CONFLICT (product_id, account_id) DO UPDATE SET rating = EXCLUDED.rating, comment = EXCLUDED.comment
RETURNING review_id, product_id, account_id, rating, comment;

-- 2. Новий стовпець is_available
UPDATE products SET is_available = false WHERE product_id = 4
RETURNING product_id, model, is_available;

-- 3. Каталог: назва будується з бренду й моделі (стовпця name вже немає)
SELECT p.product_id, b.name || ' ' || p.model AS title, c.name AS category, p.price, p.is_available,
       COUNT(r.review_id) AS reviews
FROM products p
JOIN brands b     ON b.brand_id = p.brand_id
JOIN categories c ON c.category_id = p.category_id
LEFT JOIN reviews r ON r.product_id = p.product_id
GROUP BY p.product_id, b.name, c.name
ORDER BY p.product_id;

SELECT COUNT(*) AS name_column_exists
FROM information_schema.columns
WHERE table_schema = 'electronics_store' AND table_name = 'products' AND column_name = 'name';

-- 4. CHECK-обмеження: очікується помилка reviews_rating_check
\set ON_ERROR_STOP off
INSERT INTO reviews (product_id, account_id, rating) VALUES (1, 2, 6);

UPDATE products SET is_available = true WHERE product_id = 4;
