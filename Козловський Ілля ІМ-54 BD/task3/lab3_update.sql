UPDATE customer
SET email = 'mariia@example.com'
WHERE phone = '+380000000003';

SELECT customer_id, last_name, phone, email
FROM customer
WHERE phone = '+380000000003';

SELECT title, release_year, daily_rate
FROM film
WHERE release_year < 2000
ORDER BY title;

UPDATE film
SET daily_rate = ROUND(daily_rate * 1.10, 2)
WHERE release_year < 2000;

SELECT title, release_year, daily_rate
FROM film
WHERE release_year < 2000
ORDER BY title;

BEGIN;

UPDATE rental
SET returned_at = '2026-12-18 14:00'
WHERE rental_id = 6
  AND returned_at IS NULL;

INSERT INTO payment (rental_id, amount, type, method, paid_at)
SELECT rental_id,
       CEIL(EXTRACT(EPOCH FROM returned_at - due_at) / 86400) * daily_rate,
       'штраф', 'готівка', returned_at
FROM rental
WHERE rental_id = 6
  AND returned_at > due_at;

COMMIT;

SELECT r.rental_id, r.due_at, r.returned_at, p.amount, p.type
FROM rental r
JOIN payment p ON p.rental_id = r.rental_id
WHERE r.rental_id = 6
  AND p.type = 'штраф';

UPDATE copy
SET status = 'пошкоджена'
WHERE inventory_number = 'INV-009';

SELECT copy_id, inventory_number, status
FROM copy
WHERE inventory_number = 'INV-009';
