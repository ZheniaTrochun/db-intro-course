-- Міграція існуючої бази з Лаби 2 до 3НФ зі збереженням усіх даних
BEGIN;

-- 1. Винесення фракцій із countries (усунення дублювання назв альянсів)
CREATE TABLE factions (
    faction_id SERIAL PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO factions (name)
SELECT DISTINCT faction_name
FROM countries
WHERE faction_name IS NOT NULL
ORDER BY faction_name;

ALTER TABLE countries
    ADD COLUMN faction_id INTEGER REFERENCES factions(faction_id) ON DELETE SET NULL;

UPDATE countries c
SET faction_id = f.faction_id
FROM factions f
WHERE c.faction_name = f.name;

ALTER TABLE countries
    DROP COLUMN faction_name;

-- 2. Винесення стратегічних регіонів із provinces (усунення транзитивної залежності strategic_region -> region_climate)
CREATE TABLE strategic_regions (
    region_id SERIAL PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    climate   VARCHAR(30) NOT NULL CHECK (climate IN ('temperate', 'arctic', 'arid', 'tropical'))
);

INSERT INTO strategic_regions (name, climate)
SELECT DISTINCT strategic_region, region_climate
FROM provinces
ORDER BY strategic_region;

ALTER TABLE provinces
    ADD COLUMN region_id INTEGER REFERENCES strategic_regions(region_id) ON DELETE RESTRICT;

UPDATE provinces p
SET region_id = sr.region_id
FROM strategic_regions sr
WHERE p.strategic_region = sr.name;

ALTER TABLE provinces
    ALTER COLUMN region_id SET NOT NULL,
    DROP COLUMN strategic_region,
    DROP COLUMN region_climate;

-- 3. Винесення командирів і їхніх рис із armies (1НФ для commander_traits + 3НФ для commander_name -> commander_skill)
CREATE TABLE commanders (
    commander_id SERIAL PRIMARY KEY,
    country_id   INTEGER NOT NULL REFERENCES countries(country_id) ON DELETE RESTRICT,
    full_name    VARCHAR(100) NOT NULL UNIQUE,
    skill_level  INTEGER NOT NULL CHECK (skill_level BETWEEN 1 AND 9)
);

CREATE TABLE traits (
    trait_id SERIAL PRIMARY KEY,
    name     VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE commander_traits (
    commander_id INTEGER NOT NULL REFERENCES commanders(commander_id) ON DELETE CASCADE,
    trait_id     INTEGER NOT NULL REFERENCES traits(trait_id) ON DELETE RESTRICT,
    PRIMARY KEY (commander_id, trait_id)
);

INSERT INTO commanders (country_id, full_name, skill_level)
SELECT DISTINCT t.country_id, a.commander_name, a.commander_skill
FROM armies a
INNER JOIN theaters t ON t.theater_id = a.theater_id
WHERE a.commander_name IS NOT NULL
ORDER BY a.commander_name;

INSERT INTO traits (name)
SELECT DISTINCT TRIM(trait_val) AS trait_name
FROM armies a,
     LATERAL unnest(string_to_array(a.commander_traits, ',')) AS trait_val
WHERE a.commander_traits IS NOT NULL
  AND TRIM(trait_val) <> ''
ORDER BY trait_name;

INSERT INTO commander_traits (commander_id, trait_id)
SELECT DISTINCT c.commander_id, tr.trait_id
FROM armies a
INNER JOIN commanders c ON c.full_name = a.commander_name
CROSS JOIN LATERAL unnest(string_to_array(a.commander_traits, ',')) AS trait_val
INNER JOIN traits tr ON tr.name = TRIM(trait_val)
WHERE a.commander_traits IS NOT NULL;

ALTER TABLE armies
    ADD COLUMN commander_id INTEGER REFERENCES commanders(commander_id) ON DELETE SET NULL;

UPDATE armies a
SET commander_id = c.commander_id
FROM commanders c
WHERE a.commander_name = c.full_name;

ALTER TABLE armies
    DROP COLUMN commander_name,
    DROP COLUMN commander_skill,
    DROP COLUMN commander_traits;

COMMIT;

-- Перевірка перенесених даних після нормалізації
SELECT * FROM factions ORDER BY faction_id;
SELECT * FROM strategic_regions ORDER BY region_id;
SELECT * FROM commanders ORDER BY commander_id;
SELECT * FROM traits ORDER BY trait_id;
SELECT c.full_name, tr.name AS trait_name
FROM commander_traits ct
JOIN commanders c ON c.commander_id = ct.commander_id
JOIN traits tr ON tr.trait_id = ct.trait_id
ORDER BY c.full_name, tr.name;
SELECT a.army_id, a.name AS army_name, c.full_name AS commander, c.skill_level
FROM armies a
LEFT JOIN commanders c ON c.commander_id = a.commander_id
ORDER BY a.army_id;
SELECT p.province_id, p.name AS province_name, sr.name AS region, sr.climate
FROM provinces p
JOIN strategic_regions sr ON sr.region_id = p.region_id
ORDER BY p.province_id;
