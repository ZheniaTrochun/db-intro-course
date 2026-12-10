-- Лабораторна робота №4
-- Аналітичні SQL-запити (OLAP)

-- 1. Підрахунок кількості клієнтів
SELECT COUNT(*) AS total_customers
FROM customers;

-- 2. Агрегатні функції для абонементів
SELECT
    COUNT(*) AS total_memberships,
    SUM(price) AS total_price,
    AVG(price) AS average_price,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price
FROM memberships;

-- 3. Групування абонементів за типом
SELECT
    type,
    COUNT(*) AS membership_count,
    AVG(price) AS average_price,
    SUM(price) AS total_price
FROM memberships
GROUP BY type
ORDER BY total_price DESC;

-- 4. Групування з умовою HAVING
SELECT
    type,
    COUNT(*) AS membership_count,
    AVG(price) AS average_price
FROM memberships
GROUP BY type
HAVING COUNT(*) > 1;

-- 5. INNER JOIN: клієнти та їхні абонементи
SELECT
    c.first_name,
    c.last_name,
    m.type AS membership_type,
    m.price
FROM customers c
INNER JOIN memberships m
    ON c.customer_id = m.customer_id
ORDER BY c.last_name;

-- 6. LEFT JOIN: усі клієнти та їхні абонементи
SELECT
    c.first_name,
    c.last_name,
    m.type AS membership_type,
    m.price
FROM customers c
LEFT JOIN memberships m
    ON c.customer_id = m.customer_id
ORDER BY c.customer_id;

-- 7. RIGHT JOIN: тренери та їхні тренування
SELECT
    tr.first_name,
    tr.last_name,
    tr.specialization,
    t.training_name,
    t.training_date
FROM trainings t
RIGHT JOIN trainers tr
    ON t.trainer_id = tr.trainer_id
ORDER BY tr.last_name;

-- 8. Підзапит: абонементи дорожчі за середню ціну
SELECT
    c.first_name,
    c.last_name,
    m.type,
    m.price
FROM customers c
JOIN memberships m
    ON c.customer_id = m.customer_id
WHERE m.price > (
    SELECT AVG(price)
    FROM memberships
);

-- 9. Підзапит IN: тренери, які проводять тренування
SELECT
    first_name,
    last_name,
    specialization
FROM trainers
WHERE trainer_id IN (
    SELECT trainer_id
    FROM trainings
    WHERE capacity >= 10
);

-- 10. Підзапит EXISTS: клієнти, записані на тренування
SELECT
    first_name,
    last_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM enrollments e
    WHERE e.customer_id = c.customer_id
);