INSERT INTO customer (first_name, last_name, phone, email, registered_at)
VALUES ('Наталія', 'Лисенко', '+380000000007', 'nataliia@example.com', '2026-12-18 11:30')
RETURNING customer_id, first_name, last_name;

INSERT INTO genre (name)
VALUES ('Драма'), ('Трилер')
ON CONFLICT (name) DO NOTHING;

SELECT genre_id, name
FROM genre
ORDER BY name;

BEGIN;

INSERT INTO film (title, release_year, duration_min, age_rating, daily_rate)
VALUES ('Назад у майбутнє', 1985, 116, 12, 35.00);

INSERT INTO film_genre (film_id, genre_id)
SELECT f.film_id, g.genre_id
FROM film f
CROSS JOIN genre g
WHERE f.title = 'Назад у майбутнє'
  AND g.name IN ('Фантастика', 'Пригоди', 'Комедія');

INSERT INTO copy (film_id, inventory_number, format)
SELECT film_id, 'INV-010', 'DVD'
FROM film
WHERE title = 'Назад у майбутнє';

COMMIT;

SELECT f.title, g.name AS genre, k.inventory_number, k.status
FROM film f
JOIN film_genre fg ON fg.film_id = f.film_id
JOIN genre g ON g.genre_id = fg.genre_id
JOIN copy k ON k.film_id = f.film_id
WHERE f.title = 'Назад у майбутнє'
ORDER BY g.name;

BEGIN;

INSERT INTO rental (customer_id, copy_id, rented_at, due_at, daily_rate)
SELECT c.customer_id, k.copy_id, '2026-12-18 12:00', '2026-12-20 12:00', f.daily_rate
FROM customer c
CROSS JOIN copy k
JOIN film f ON f.film_id = k.film_id
WHERE c.phone = '+380000000007'
  AND k.inventory_number = 'INV-010';

INSERT INTO payment (rental_id, amount, type, method, paid_at)
SELECT r.rental_id, r.daily_rate * 2, 'прокат', 'картка', '2026-12-18 12:00'
FROM rental r
JOIN copy k ON k.copy_id = r.copy_id
WHERE k.inventory_number = 'INV-010'
  AND r.returned_at IS NULL;

COMMIT;

SELECT r.rental_id, c.last_name, f.title, p.amount, p.method
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN copy k ON k.copy_id = r.copy_id
JOIN film f ON f.film_id = k.film_id
JOIN payment p ON p.rental_id = r.rental_id
WHERE k.inventory_number = 'INV-010';
