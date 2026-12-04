-- ЛР4, частина 1: агрегація, GROUP BY, HAVING.
-- Перед запуском виконати скрипти ЛР2 (чисті дані).

-- Загальна статистика оплат
SELECT COUNT(*)              AS payments_count,
       SUM(amount)           AS total_revenue,
       ROUND(AVG(amount), 2) AS avg_payment,
       MIN(amount)           AS min_payment,
       MAX(amount)           AS max_payment
FROM Payment;

-- Найдешевший, найдорожчий і середній абонемент
SELECT MIN(price)           AS min_price,
       MAX(price)           AS max_price,
       ROUND(AVG(price), 2) AS avg_price
FROM Membership;