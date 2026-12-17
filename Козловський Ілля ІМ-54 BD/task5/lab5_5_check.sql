SELECT f.film_id,
       f.title,
       STRING_AGG(d.full_name || ', ' || d.birth_year, '; ' ORDER BY d.director_id) AS directors,
       s.name AS studio_name,
       s.country AS studio_country
FROM film f
JOIN studio s ON s.studio_id = f.studio_id
JOIN film_director fd ON fd.film_id = f.film_id
JOIN director d ON d.director_id = fd.director_id
GROUP BY f.film_id, f.title, s.name, s.country
ORDER BY f.film_id;

SELECT * FROM director ORDER BY director_id;

SELECT * FROM studio ORDER BY studio_id;

SELECT 'customer' AS table_name, COUNT(*) AS row_count FROM customer
UNION ALL SELECT 'film',          COUNT(*) FROM film
UNION ALL SELECT 'studio',        COUNT(*) FROM studio
UNION ALL SELECT 'director',      COUNT(*) FROM director
UNION ALL SELECT 'film_director', COUNT(*) FROM film_director
UNION ALL SELECT 'genre',         COUNT(*) FROM genre
UNION ALL SELECT 'film_genre',    COUNT(*) FROM film_genre
UNION ALL SELECT 'copy',          COUNT(*) FROM copy
UNION ALL SELECT 'rental',        COUNT(*) FROM rental
UNION ALL SELECT 'payment',       COUNT(*) FROM payment;
