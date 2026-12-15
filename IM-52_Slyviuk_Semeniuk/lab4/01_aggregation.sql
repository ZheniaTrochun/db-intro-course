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

-- Кількість проданих абонементів і виручка за кожним типом
SELECT type, COUNT(*) AS sold, SUM(price) AS revenue
FROM Membership
GROUP BY type
ORDER BY sold DESC;

-- Оплати за способом оплати
SELECT method, COUNT(*) AS payments_count, SUM(amount) AS total
FROM Payment
GROUP BY method;

-- Лише ті способи оплати, через які надійшло понад 5000 грн
SELECT method, SUM(amount) AS total
FROM Payment
GROUP BY method
HAVING SUM(amount) > 5000;

-- Виручка кожного клубу (Club + Membership + Payment)
SELECT c.name AS club, COUNT(p.payment_id) AS payments_count, SUM(p.amount) AS revenue
FROM Club c
JOIN Membership m ON m.club_id = c.club_id
JOIN Payment p    ON p.membership_id = m.membership_id
GROUP BY c.name
ORDER BY revenue DESC;