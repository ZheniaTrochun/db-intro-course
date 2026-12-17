BEGIN;

CREATE TABLE director (
    director_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL UNIQUE,
    birth_year  SMALLINT NOT NULL CHECK (birth_year BETWEEN 1800 AND 2100)
);

INSERT INTO director (full_name, birth_year)
SELECT director_name, director_birth_year
FROM film_director
GROUP BY director_name, director_birth_year
ORDER BY MIN(film_id), director_birth_year;

ALTER TABLE film_director ADD COLUMN director_id INTEGER REFERENCES director(director_id);

UPDATE film_director fd
SET director_id = d.director_id
FROM director d
WHERE d.full_name = fd.director_name;

ALTER TABLE film_director DROP CONSTRAINT film_director_pkey;
ALTER TABLE film_director
    DROP COLUMN director_name,
    DROP COLUMN director_birth_year,
    ALTER COLUMN director_id SET NOT NULL,
    ADD PRIMARY KEY (film_id, director_id);

COMMIT;
