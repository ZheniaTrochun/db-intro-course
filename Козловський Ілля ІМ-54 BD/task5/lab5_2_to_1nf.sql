BEGIN;

CREATE TABLE film_director (
    film_id             INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    director_name       VARCHAR(100) NOT NULL,
    director_birth_year SMALLINT NOT NULL,
    PRIMARY KEY (film_id, director_name)
);

INSERT INTO film_director (film_id, director_name, director_birth_year)
SELECT f.film_id,
       split_part(d.item, ', ', 1),
       split_part(d.item, ', ', 2)::SMALLINT
FROM film f
CROSS JOIN LATERAL string_to_table(f.directors, '; ') AS d(item);

ALTER TABLE film DROP COLUMN directors;

COMMIT;
