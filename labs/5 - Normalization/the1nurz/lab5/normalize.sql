-- Виконувати після source.sql та schema.sql. Усі етапи в одній транзакції.
BEGIN;
SET LOCAL search_path = public, pg_catalog;

-- Вихідна форма каталогу: один рядок на книгу і повторювана група авторів.
CREATE TEMP TABLE catalog_import ON COMMIT DROP AS
SELECT b.book_id, b.title, b.isbn, b.publication_year,
       COALESCE(
           jsonb_agg(jsonb_build_object(
               'author_id', a.author_id, 'first_name', a.first_name, 'last_name', a.last_name
           ) ORDER BY a.author_id) FILTER (WHERE a.author_id IS NOT NULL),
           '[]'::jsonb
       ) AS authors
FROM lab5_source.book b
LEFT JOIN lab5_source.book_author ba USING (book_id)
LEFT JOIN lab5_source.author a USING (author_id)
GROUP BY b.book_id, b.title, b.isbn, b.publication_year;
ALTER TABLE catalog_import ADD PRIMARY KEY (book_id);

-- 1НФ: один автор у рядку, ідентифікатори книги й автора утворюють ключ.
CREATE TEMP TABLE catalog_1nf ON COMMIT DROP AS
SELECT c.book_id, c.title, c.isbn, c.publication_year,
       a.author_id, a.first_name AS author_first_name, a.last_name AS author_last_name
FROM catalog_import c
CROSS JOIN LATERAL jsonb_to_recordset(c.authors)
    AS a(author_id integer, first_name varchar(100), last_name varchar(100));
ALTER TABLE catalog_1nf ADD PRIMARY KEY (book_id, author_id);

-- Незалежна звірка атомарних рядків перед їх декомпозицією.
DO $$
BEGIN
    IF EXISTS (
        WITH expected AS (
            SELECT b.book_id, b.title, b.isbn, b.publication_year,
                   a.author_id, a.first_name AS author_first_name, a.last_name AS author_last_name
            FROM lab5_source.book_author ba
            JOIN lab5_source.book b USING (book_id)
            JOIN lab5_source.author a USING (author_id)
        )
        (SELECT * FROM catalog_1nf EXCEPT ALL SELECT * FROM expected)
        UNION ALL
        (SELECT * FROM expected EXCEPT ALL SELECT * FROM catalog_1nf)
    ) THEN
        RAISE EXCEPTION 'Catalog 1NF: rows differ from source';
    END IF;
END;
$$;

-- Журнал видач: атомарний, у 2НФ, але містить реквізити двох сутностей.
CREATE TEMP TABLE loan_register ON COMMIT DROP AS
SELECT l.loan_id, l.book_id, l.member_id, l.loan_date, l.due_date, l.return_date,
       b.title, b.isbn, b.publication_year,
       m.first_name, m.last_name, m.email, m.phone
FROM lab5_source.loan l
JOIN lab5_source.book b USING (book_id)
JOIN lab5_source.member m USING (member_id);
ALTER TABLE loan_register ADD PRIMARY KEY (loan_id);

-- 2НФ каталогу: реквізити переносяться за відповідними частинами ключа.
INSERT INTO public.book (book_id, title, isbn, publication_year)
SELECT DISTINCT book_id, title, isbn, publication_year FROM catalog_1nf
UNION ALL
SELECT book_id, title, isbn, publication_year
FROM catalog_import WHERE authors = '[]'::jsonb;

INSERT INTO public.author (author_id, first_name, last_name)
SELECT DISTINCT author_id, author_first_name, author_last_name FROM catalog_1nf
UNION ALL
SELECT a.author_id, a.first_name, a.last_name
FROM lab5_source.author a
WHERE NOT EXISTS (SELECT FROM catalog_1nf c WHERE c.author_id = a.author_id);

ALTER TABLE catalog_1nf
    DROP COLUMN title,
    DROP COLUMN isbn,
    DROP COLUMN publication_year,
    DROP COLUMN author_first_name,
    DROP COLUMN author_last_name;

INSERT INTO public.book_author (book_id, author_id)
SELECT book_id, author_id FROM catalog_1nf;

-- 3НФ журналу: контакти визначаються member_id, реквізити книги — book_id.
-- Книги вже завантажені з каталогу. Читачів без позик беремо з довідника.
INSERT INTO public.member (member_id, first_name, last_name, email, phone)
SELECT DISTINCT member_id, first_name, last_name, email, phone FROM loan_register
UNION ALL
SELECT m.member_id, m.first_name, m.last_name, m.email, m.phone
FROM lab5_source.member m
WHERE NOT EXISTS (SELECT FROM loan_register r WHERE r.member_id = m.member_id);

ALTER TABLE loan_register
    DROP COLUMN title,
    DROP COLUMN isbn,
    DROP COLUMN publication_year,
    DROP COLUMN first_name,
    DROP COLUMN last_name,
    DROP COLUMN email,
    DROP COLUMN phone;

INSERT INTO public.loan (loan_id, book_id, member_id, loan_date, due_date, return_date)
SELECT loan_id, book_id, member_id, loan_date, due_date, return_date
FROM loan_register;

COMMIT;
