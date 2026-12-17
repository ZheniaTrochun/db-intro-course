SELECT title, release_year, daily_rate
FROM film
WHERE daily_rate <= 40
ORDER BY daily_rate, title;

SELECT customer_id, first_name, last_name, phone
FROM customer
WHERE email IS NULL
ORDER BY customer_id;

SELECT film_id, title
FROM film
WHERE title LIKE 'Т%'
ORDER BY title;

SELECT c.last_name, f.title, k.inventory_number, r.due_at
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN copy k ON k.copy_id = r.copy_id
JOIN film f ON f.film_id = k.film_id
WHERE r.returned_at IS NULL
ORDER BY r.due_at;

SELECT r.rental_id, c.last_name, c.phone, r.due_at
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
WHERE r.returned_at IS NULL
  AND r.due_at < '2026-12-17 12:00';

SELECT payment_id, rental_id, amount, paid_at
FROM payment
WHERE method = 'картка'
ORDER BY paid_at DESC
LIMIT 3;
