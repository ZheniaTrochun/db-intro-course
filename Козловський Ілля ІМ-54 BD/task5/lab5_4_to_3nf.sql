BEGIN;

CREATE TABLE studio (
    studio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    country   VARCHAR(50) NOT NULL
);

INSERT INTO studio (name, country)
SELECT studio_name, studio_country
FROM film
GROUP BY studio_name, studio_country
ORDER BY MIN(film_id);

ALTER TABLE film ADD COLUMN studio_id INTEGER REFERENCES studio(studio_id);

UPDATE film f
SET studio_id = s.studio_id
FROM studio s
WHERE s.name = f.studio_name;

ALTER TABLE film
    ALTER COLUMN studio_id SET NOT NULL,
    DROP COLUMN studio_name,
    DROP COLUMN studio_country;

COMMIT;
