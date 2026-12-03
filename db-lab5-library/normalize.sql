BEGIN;
CREATE TEMP TABLE catalog_raw AS
SELECT e.*,
 (SELECT array_agg(c.inventory_number ORDER BY c.inventory_number)
  FROM copy c WHERE c.edition_id=e.edition_id) AS copies,
 coalesce((SELECT jsonb_agg(jsonb_build_object(
  'author_id',a.author_id,'given_name',a.given_name,'family_name',a.family_name,'pen_name',a.pen_name)
  ORDER BY a.author_id)
  FROM authorship s JOIN author a USING(author_id) WHERE s.edition_id=e.edition_id),'[]'::jsonb) AS authors
FROM edition e;
ALTER TABLE catalog_raw ADD PRIMARY KEY(edition_id);
SELECT edition_id,title,copies,authors FROM catalog_raw ORDER BY edition_id;
CREATE TEMP TABLE copy_flat AS
SELECT c.inventory_number,r.edition_id,r.title,r.language,r.publication_year,r.publisher_name
FROM catalog_raw r CROSS JOIN LATERAL unnest(r.copies) AS c(inventory_number);
ALTER TABLE copy_flat ADD PRIMARY KEY(inventory_number);
CREATE TEMP TABLE authorship_flat AS
SELECT a.author_id,r.edition_id,r.title,r.language,r.publication_year,r.publisher_name,
 a.given_name,a.family_name,a.pen_name
FROM catalog_raw r CROSS JOIN LATERAL jsonb_to_recordset(r.authors)
 AS a(author_id integer,given_name text,family_name text,pen_name text);
ALTER TABLE authorship_flat ADD PRIMARY KEY(author_id,edition_id);
SELECT '1NF' AS stage,(SELECT count(*) FROM copy_flat) AS copies,
 (SELECT count(*) FROM authorship_flat) AS authorships;
CREATE TEMP TABLE author_2nf AS SELECT DISTINCT author_id,given_name,family_name,pen_name FROM authorship_flat;
ALTER TABLE author_2nf ADD PRIMARY KEY(author_id);
CREATE TEMP TABLE edition_2nf AS SELECT DISTINCT edition_id,title,language,publication_year,publisher_name FROM copy_flat;
ALTER TABLE edition_2nf ADD PRIMARY KEY(edition_id);
ALTER TABLE authorship_flat DROP COLUMN title,DROP COLUMN language,
 DROP COLUMN publication_year,DROP COLUMN publisher_name,
 DROP COLUMN given_name,DROP COLUMN family_name,DROP COLUMN pen_name;
ALTER TABLE authorship_flat RENAME TO authorship_2nf;
ALTER TABLE copy_flat RENAME TO copy_2nf;
SELECT '2NF' AS stage,(SELECT count(*) FROM author_2nf) AS authors,
 (SELECT count(*) FROM edition_2nf) AS editions;
ALTER TABLE copy_2nf DROP COLUMN title,DROP COLUMN language,
 DROP COLUMN publication_year,DROP COLUMN publisher_name;
ALTER TABLE copy_2nf RENAME TO copy_3nf;
ALTER TABLE author_2nf RENAME TO author_3nf;
ALTER TABLE edition_2nf RENAME TO edition_3nf;
ALTER TABLE authorship_2nf RENAME TO authorship_3nf;
ALTER TABLE copy_3nf ADD FOREIGN KEY(edition_id) REFERENCES edition_3nf;
ALTER TABLE authorship_3nf ADD FOREIGN KEY(author_id) REFERENCES author_3nf,
 ADD FOREIGN KEY(edition_id) REFERENCES edition_3nf;
SELECT '3NF' AS stage,(SELECT count(*) FROM author_3nf) AS authors,
 (SELECT count(*) FROM edition_3nf) AS editions,(SELECT count(*) FROM authorship_3nf) AS authorships,
 (SELECT count(*) FROM copy_3nf) AS copies;
DO $$
DECLARE pair text[];
BEGIN
 FOREACH pair SLICE 1 IN ARRAY ARRAY[
  ARRAY['author','author_3nf'],ARRAY['edition','edition_3nf'],
  ARRAY['authorship','authorship_3nf'],ARRAY['copy','copy_3nf']]
 LOOP
  EXECUTE format('CREATE TEMP TABLE comparison_delta AS
   (SELECT * FROM public.%I EXCEPT ALL SELECT * FROM %I)
   UNION ALL (SELECT * FROM %I EXCEPT ALL SELECT * FROM public.%I)',pair[1],pair[2],pair[2],pair[1]);
  IF EXISTS(SELECT 1 FROM comparison_delta) THEN
   RAISE EXCEPTION 'Data loss or extra rows in %',pair[1];
  END IF;
  DROP TABLE comparison_delta;
 END LOOP;
END $$;
SELECT 'PASS: all four catalog relations restored without data loss' AS result;
SELECT 'reader and loan unchanged' AS result,
 (SELECT count(*) FROM reader) AS readers,(SELECT count(*) FROM loan) AS loans;
ROLLBACK;
