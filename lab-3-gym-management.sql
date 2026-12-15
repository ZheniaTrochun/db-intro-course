-- Лабораторна робота №3
-- Маніпулювання даними SQL (OLTP)
-- База даних: gym_management

-- 1. Перегляд даних про клієнтів
SELECT
    customer_id,
    first_name,
    last_name,
    phone,
    email
FROM customers;

-- 2. Вибірка лише активних клієнтів
SELECT
    customer_id,
    first_name,
    last_name,
    is_active
FROM customers
WHERE is_active = TRUE;

-- 3. Додавання тестового клієнта
INSERT INTO customers (
    customer_id,
    first_name,
    last_name,
    phone,
    email,
    registration_date,
    is_active
)
VALUES (
    6,
    'Тест',
    'Лабораторний',
    '+380991112233',
    'test.lab@example.com',
    CURRENT_DATE,
    TRUE
)
RETURNING *;

-- 4. Оновлення електронної пошти тестового клієнта
UPDATE customers
SET email = 'test.updated@example.com'
WHERE customer_id = 6
RETURNING *;

-- 5. Видалення тестового клієнта
DELETE FROM customers
WHERE customer_id = 6
RETURNING *;

-- 6. Перевірка кількості записів у всіх таблицях
SELECT 'customers' AS table_name, COUNT(*) AS total FROM customers
UNION ALL
SELECT 'trainers', COUNT(*) FROM trainers
UNION ALL
SELECT 'memberships', COUNT(*) FROM memberships
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'trainings', COUNT(*) FROM trainings
UNION ALL
SELECT 'enrollments', COUNT(*) FROM enrollments;
