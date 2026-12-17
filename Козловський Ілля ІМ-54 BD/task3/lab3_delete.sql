SELECT copy_id, inventory_number, status
FROM copy
WHERE status = 'списана'
  AND NOT EXISTS (SELECT 1 FROM rental WHERE rental.copy_id = copy.copy_id);

DELETE FROM copy
WHERE status = 'списана'
  AND NOT EXISTS (SELECT 1 FROM rental WHERE rental.copy_id = copy.copy_id);

SELECT copy_id, inventory_number, status
FROM copy
WHERE status = 'списана';

DELETE FROM genre
WHERE NOT EXISTS (SELECT 1 FROM film_genre WHERE film_genre.genre_id = genre.genre_id)
RETURNING name;

SELECT COUNT(*) AS genre_links
FROM film_genre
WHERE film_id = 7;

DELETE FROM film
WHERE film_id = 7
  AND title = 'Дюна';

SELECT COUNT(*) AS genre_links
FROM film_genre
WHERE film_id = 7;

BEGIN;

DELETE FROM payment
WHERE type = 'штраф';

SELECT COUNT(*) AS fines
FROM payment
WHERE type = 'штраф';

ROLLBACK;

SELECT COUNT(*) AS fines
FROM payment
WHERE type = 'штраф';
