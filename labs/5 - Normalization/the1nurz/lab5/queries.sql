-- Q1. Кількості до і після перенесення.
SELECT 'member' AS table_name, (SELECT count(*) FROM lab5_source.member) AS source_rows,
       (SELECT count(*) FROM public.member) AS final_rows
UNION ALL SELECT 'author', (SELECT count(*) FROM lab5_source.author), (SELECT count(*) FROM public.author)
UNION ALL SELECT 'book', (SELECT count(*) FROM lab5_source.book), (SELECT count(*) FROM public.book)
UNION ALL SELECT 'book_author', (SELECT count(*) FROM lab5_source.book_author), (SELECT count(*) FROM public.book_author)
UNION ALL SELECT 'loan', (SELECT count(*) FROM lab5_source.loan), (SELECT count(*) FROM public.loan);

-- Q2. Відновлення каталогу навіть для книги без пари в book_author.
SELECT b.book_id, b.title, b.isbn, b.publication_year,
       COALESCE(
           jsonb_agg(jsonb_build_object(
               'author_id', a.author_id, 'first_name', a.first_name, 'last_name', a.last_name
           ) ORDER BY a.author_id) FILTER (WHERE a.author_id IS NOT NULL),
           '[]'::jsonb
       ) AS authors
FROM public.book b
LEFT JOIN public.book_author ba USING (book_id)
LEFT JOIN public.author a USING (author_id)
GROUP BY b.book_id, b.title, b.isbn, b.publication_year
ORDER BY b.book_id;

-- Q3. Відновлення журналу видач через первинні та зовнішні ключі.
SELECT l.loan_id, l.book_id, l.member_id, l.loan_date, l.due_date, l.return_date,
       b.title, b.isbn, b.publication_year,
       m.first_name, m.last_name, m.email, m.phone
FROM public.loan l
JOIN public.book b USING (book_id)
JOIN public.member m USING (member_id)
ORDER BY l.loan_id;

-- Q4. Перевірка втрат, зайвих рядків і зміни кратності.
WITH catalog_before AS (
    SELECT b.book_id, b.title, b.isbn, b.publication_year,
           a.author_id, a.first_name AS author_first_name, a.last_name AS author_last_name
    FROM lab5_source.book_author ba
    JOIN lab5_source.book b USING (book_id)
    JOIN lab5_source.author a USING (author_id)
), catalog_after AS (
    SELECT b.book_id, b.title, b.isbn, b.publication_year,
           a.author_id, a.first_name AS author_first_name, a.last_name AS author_last_name
    FROM public.book_author ba
    JOIN public.book b USING (book_id)
    JOIN public.author a USING (author_id)
), loans_before AS (
    SELECT l.loan_id, l.book_id, l.member_id, l.loan_date, l.due_date, l.return_date,
           b.title, b.isbn, b.publication_year,
           m.first_name, m.last_name, m.email, m.phone
    FROM lab5_source.loan l
    JOIN lab5_source.book b USING (book_id)
    JOIN lab5_source.member m USING (member_id)
), loans_after AS (
    SELECT l.loan_id, l.book_id, l.member_id, l.loan_date, l.due_date, l.return_date,
           b.title, b.isbn, b.publication_year,
           m.first_name, m.last_name, m.email, m.phone
    FROM public.loan l
    JOIN public.book b USING (book_id)
    JOIN public.member m USING (member_id)
)
SELECT 'catalog_1nf' AS dataset,
       (SELECT count(*) FROM (TABLE catalog_before EXCEPT ALL TABLE catalog_after) d) AS missing_rows,
       (SELECT count(*) FROM (TABLE catalog_after EXCEPT ALL TABLE catalog_before) d) AS extra_rows
UNION ALL
SELECT 'loan_register',
       (SELECT count(*) FROM (TABLE loans_before EXCEPT ALL TABLE loans_after) d),
       (SELECT count(*) FROM (TABLE loans_after EXCEPT ALL TABLE loans_before) d);

-- Q5. Доступні книги та прострочені видачі на дату з лабораторної №3.
SELECT b.book_id, b.title
FROM public.book b
WHERE NOT EXISTS (
    SELECT FROM public.loan l WHERE l.book_id = b.book_id AND l.return_date IS NULL
)
ORDER BY b.book_id;

SELECT loan_id, book_id, due_date
FROM public.loan
WHERE return_date IS NULL AND due_date < DATE '2026-11-25'
ORDER BY loan_id;

-- Q6. Контрольний агрегат з лабораторної №4.
SELECT count(*) AS completed_loans,
       sum(return_date - loan_date) AS total_days,
       round(avg(return_date - loan_date), 2) AS average_days
FROM public.loan
WHERE return_date IS NOT NULL;
