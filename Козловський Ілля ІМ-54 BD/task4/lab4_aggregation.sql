SELECT COUNT(*) AS payments,
       SUM(amount) AS total,
       ROUND(AVG(amount), 2) AS average,
       MIN(amount) AS smallest,
       MAX(amount) AS largest
FROM payment;

SELECT TO_CHAR(paid_at, 'YYYY-MM') AS month,
       type,
       COUNT(*) AS payments,
       SUM(amount) AS total
FROM payment
GROUP BY TO_CHAR(paid_at, 'YYYY-MM'), type
ORDER BY month, type;

SELECT g.name AS genre,
       COUNT(*) AS films,
       ROUND(AVG(f.daily_rate), 2) AS average_rate
FROM genre g
JOIN film_genre fg ON fg.genre_id = g.genre_id
JOIN film f ON f.film_id = fg.film_id
GROUP BY g.genre_id, g.name
HAVING COUNT(*) >= 3
ORDER BY films DESC;

SELECT c.customer_id,
       c.last_name,
       COUNT(*) AS payments,
       SUM(p.amount) AS total_paid
FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY c.customer_id, c.last_name
ORDER BY total_paid DESC, c.customer_id;
