ALTER TABLE videos ADD COLUMN IF NOT EXISTS category_list TEXT;

UPDATE videos
SET category_list = CASE video_id
    WHEN '10000000-0000-0000-0000-000000000001' THEN 'Programming,C#'
    WHEN '10000000-0000-0000-0000-000000000002' THEN 'Databases,PostgreSQL'
    WHEN '10000000-0000-0000-0000-000000000003' THEN 'Databases,Design'
    WHEN '10000000-0000-0000-0000-000000000004' THEN 'Tools,Git'
    WHEN '10000000-0000-0000-0000-000000000005' THEN 'Databases,SQL'
    WHEN '10000000-0000-0000-0000-000000000006' THEN 'Databases,Prisma'
    ELSE 'Other'
END;

DROP TABLE IF EXISTS video_catalog_raw CASCADE;

CREATE TABLE video_catalog_raw AS
SELECT
    v.video_id,
    v.title,
    v.user_id AS author_id,
    u.username AS author_username,
    v.category_list
FROM videos v
JOIN users u ON u.user_id = v.user_id;

SELECT *
FROM video_catalog_raw
ORDER BY title;

DROP TABLE IF EXISTS video_catalog_1nf CASCADE;

CREATE TABLE video_catalog_1nf AS
SELECT
    r.video_id,
    r.title,
    r.author_id,
    r.author_username,
    btrim(category_name) AS category_name
FROM video_catalog_raw r
CROSS JOIN LATERAL regexp_split_to_table(r.category_list, ',') AS category_name;

ALTER TABLE video_catalog_1nf
ADD CONSTRAINT pk_video_catalog_1nf PRIMARY KEY (video_id, category_name);

SELECT *
FROM video_catalog_1nf
ORDER BY title, category_name;

DROP TABLE IF EXISTS video_category_2nf CASCADE;
DROP TABLE IF EXISTS video_2nf CASCADE;

CREATE TABLE video_2nf AS
SELECT DISTINCT
    video_id,
    title,
    author_id,
    author_username
FROM video_catalog_1nf;

ALTER TABLE video_2nf
ADD PRIMARY KEY (video_id);

CREATE TABLE video_category_2nf AS
SELECT
    video_id,
    category_name
FROM video_catalog_1nf;

ALTER TABLE video_category_2nf
ADD PRIMARY KEY (video_id, category_name);

SELECT *
FROM video_2nf
ORDER BY title;

SELECT *
FROM video_category_2nf
ORDER BY video_id, category_name;

CREATE TABLE IF NOT EXISTS categories (
    category_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(80) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS video_categories (
    video_id UUID NOT NULL REFERENCES videos(video_id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(category_id) ON DELETE CASCADE,
    PRIMARY KEY (video_id, category_id)
);

INSERT INTO categories (name)
SELECT DISTINCT category_name
FROM video_category_2nf
ON CONFLICT (name) DO NOTHING;

INSERT INTO video_categories (video_id, category_id)
SELECT
    vc.video_id,
    c.category_id
FROM video_category_2nf vc
JOIN categories c ON c.name = vc.category_name
ON CONFLICT DO NOTHING;

ALTER TABLE videos
DROP COLUMN IF EXISTS category_list;

SELECT *
FROM categories
ORDER BY name;

SELECT
    v.video_id,
    v.title,
    u.username AS author,
    c.name AS category
FROM video_categories vc
JOIN videos v ON v.video_id = vc.video_id
JOIN users u ON u.user_id = v.user_id
JOIN categories c ON c.category_id = vc.category_id
ORDER BY v.title, c.name;
