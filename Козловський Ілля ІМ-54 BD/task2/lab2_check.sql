SELECT * FROM customer;
SELECT * FROM film;
SELECT * FROM genre;
SELECT * FROM film_genre;
SELECT * FROM copy;
SELECT * FROM rental;
SELECT * FROM payment;

SELECT 'customer' AS table_name, COUNT(*) AS row_count FROM customer
UNION ALL SELECT 'film',       COUNT(*) FROM film
UNION ALL SELECT 'genre',      COUNT(*) FROM genre
UNION ALL SELECT 'film_genre', COUNT(*) FROM film_genre
UNION ALL SELECT 'copy',       COUNT(*) FROM copy
UNION ALL SELECT 'rental',     COUNT(*) FROM rental
UNION ALL SELECT 'payment',    COUNT(*) FROM payment;

