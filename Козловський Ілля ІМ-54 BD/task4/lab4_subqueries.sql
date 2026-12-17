SELECT film_id,
       title,
       daily_rate,
       ROUND((SELECT AVG(daily_rate) FROM film), 2) AS average_rate,
       ROUND(daily_rate - (SELECT AVG(daily_rate) FROM film), 2) AS difference
FROM film
ORDER BY difference DESC, film_id;

SELECT p.payment_id, c.last_name, p.amount, p.type
FROM payment p
JOIN rental r ON r.rental_id = p.rental_id
JOIN customer c ON c.customer_id = r.customer_id
WHERE p.amount > (SELECT AVG(amount) FROM payment)
ORDER BY p.amount DESC;

SELECT c.customer_id, c.last_name, SUM(p.amount) AS total_paid
FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY c.customer_id, c.last_name
HAVING SUM(p.amount) > (
    SELECT AVG(t.customer_total)
    FROM (
        SELECT SUM(p2.amount) AS customer_total
        FROM rental r2
        JOIN payment p2 ON p2.rental_id = r2.rental_id
        GROUP BY r2.customer_id
    ) t
)
ORDER BY c.customer_id;

SELECT c.customer_id, c.last_name, f.title, r.rented_at
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN copy k ON k.copy_id = r.copy_id
JOIN film f ON f.film_id = k.film_id
WHERE r.rented_at = (
    SELECT MAX(r2.rented_at)
    FROM rental r2
    WHERE r2.customer_id = r.customer_id
)
ORDER BY c.customer_id;

SELECT f.film_id, f.title
FROM film f
WHERE NOT EXISTS (
    SELECT 1
    FROM copy k
    JOIN rental r ON r.copy_id = k.copy_id
    WHERE k.film_id = f.film_id
)
ORDER BY f.film_id;
