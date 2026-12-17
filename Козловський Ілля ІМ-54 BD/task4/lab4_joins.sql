SELECT r.rental_id, c.last_name, f.title, k.inventory_number, r.rented_at
FROM rental r
INNER JOIN customer c ON c.customer_id = r.customer_id
INNER JOIN copy k ON k.copy_id = r.copy_id
INNER JOIN film f ON f.film_id = k.film_id
ORDER BY r.rental_id;

SELECT c.customer_id, c.last_name, COUNT(r.rental_id) AS rentals
FROM customer c
LEFT JOIN rental r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.last_name
ORDER BY rentals DESC, c.customer_id;

SELECT f.film_id, f.title, COUNT(k.copy_id) AS copies
FROM copy k
RIGHT JOIN film f ON f.film_id = k.film_id
GROUP BY f.film_id, f.title
ORDER BY copies DESC, f.film_id;

SELECT COALESCE(n.film_id, d.film_id) AS film_id,
       COALESCE(n.title, d.title) AS title,
       COALESCE(n.rentals, 0) AS november,
       COALESCE(d.rentals, 0) AS december
FROM (
    SELECT f.film_id, f.title, COUNT(*) AS rentals
    FROM rental r
    JOIN copy k ON k.copy_id = r.copy_id
    JOIN film f ON f.film_id = k.film_id
    WHERE r.rented_at >= '2026-11-01' AND r.rented_at < '2026-12-01'
    GROUP BY f.film_id, f.title
) n
FULL JOIN (
    SELECT f.film_id, f.title, COUNT(*) AS rentals
    FROM rental r
    JOIN copy k ON k.copy_id = r.copy_id
    JOIN film f ON f.film_id = k.film_id
    WHERE r.rented_at >= '2026-12-01' AND r.rented_at < '2027-01-01'
    GROUP BY f.film_id, f.title
) d ON d.film_id = n.film_id
ORDER BY film_id;

SELECT f.film_id, f.title, t.format AS missing_format
FROM film f
CROSS JOIN (VALUES ('DVD'::copy_format), ('Blu-ray'::copy_format)) AS t(format)
LEFT JOIN copy k ON k.film_id = f.film_id AND k.format = t.format
WHERE k.copy_id IS NULL
ORDER BY f.film_id, t.format;
