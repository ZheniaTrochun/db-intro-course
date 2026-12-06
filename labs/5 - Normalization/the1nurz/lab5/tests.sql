-- Виконувати після normalize.sql. Усі тестові зміни відкочуються.
BEGIN;

CREATE TEMP TABLE test_results (
    test_id text PRIMARY KEY,
    description text NOT NULL,
    passed boolean NOT NULL,
    detail text
);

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
), import_before AS (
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
    GROUP BY b.book_id, b.title, b.isbn, b.publication_year
), import_after AS (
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
)
INSERT INTO test_results (test_id, description, passed)
VALUES
    ('T01', 'Дані member',
     NOT EXISTS (
         (TABLE lab5_source.member EXCEPT ALL TABLE public.member)
         UNION ALL
         (TABLE public.member EXCEPT ALL TABLE lab5_source.member)
     ) AND (SELECT count(*) FROM public.member) = 5),
    ('T02', 'Дані author',
     NOT EXISTS (
         (TABLE lab5_source.author EXCEPT ALL TABLE public.author)
         UNION ALL
         (TABLE public.author EXCEPT ALL TABLE lab5_source.author)
     ) AND (SELECT count(*) FROM public.author) = 5),
    ('T03', 'Дані book',
     NOT EXISTS (
         (TABLE lab5_source.book EXCEPT ALL TABLE public.book)
         UNION ALL
         (TABLE public.book EXCEPT ALL TABLE lab5_source.book)
     ) AND (SELECT count(*) FROM public.book) = 5),
    ('T04', 'Дані book_author і правило B9 для зразка',
     NOT EXISTS (
         (TABLE lab5_source.book_author EXCEPT ALL TABLE public.book_author)
         UNION ALL
         (TABLE public.book_author EXCEPT ALL TABLE lab5_source.book_author)
     ) AND (SELECT count(*) FROM public.book_author) = 6
       AND NOT EXISTS (
           SELECT FROM public.book b
           WHERE NOT EXISTS (SELECT FROM public.book_author ba WHERE ba.book_id = b.book_id)
       )),
    ('T05', 'Дані loan',
     NOT EXISTS (
         (TABLE lab5_source.loan EXCEPT ALL TABLE public.loan)
         UNION ALL
         (TABLE public.loan EXCEPT ALL TABLE lab5_source.loan)
     ) AND (SELECT count(*) FROM public.loan) = 9),
    ('T06', 'Каталог 1НФ відновлено',
     NOT EXISTS (
         (TABLE catalog_before EXCEPT ALL TABLE catalog_after)
         UNION ALL
         (TABLE catalog_after EXCEPT ALL TABLE catalog_before)
     )),
    ('T07', 'Журнал видач відновлено',
     NOT EXISTS (
         (TABLE loans_before EXCEPT ALL TABLE loans_after)
         UNION ALL
         (TABLE loans_after EXCEPT ALL TABLE loans_before)
     )),
    ('T08', 'Групи авторів відновлено',
     NOT EXISTS (
         (TABLE import_before EXCEPT ALL TABLE import_after)
         UNION ALL
         (TABLE import_after EXCEPT ALL TABLE import_before)
     )),
    ('T09', 'Доступні книги 2 і 5',
     ARRAY(
         SELECT b.book_id FROM public.book b
         WHERE NOT EXISTS (
             SELECT FROM public.loan l WHERE l.book_id = b.book_id AND l.return_date IS NULL
         )
         ORDER BY b.book_id
     ) = ARRAY[2, 5]),
    ('T10', 'Прострочені позики 2, 4 і 5',
     ARRAY(
         SELECT loan_id FROM public.loan
         WHERE return_date IS NULL AND due_date < DATE '2026-11-25'
         ORDER BY loan_id
     ) = ARRAY[2, 4, 5]),
    ('T11', 'Шість завершених позик, 80 днів, середнє 13,33',
     (
         SELECT (count(*), sum(return_date - loan_date), round(avg(return_date - loan_date), 2))
                = (6, 80, 13.33)
         FROM public.loan WHERE return_date IS NOT NULL
     ));

-- Навіть якщо команда помилково успішна, виняток відкотить її під-транзакцію.
CREATE FUNCTION pg_temp.try_statement(statement text)
RETURNS text LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE statement;
    RAISE SQLSTATE 'ZX001';
EXCEPTION
    WHEN SQLSTATE 'ZX001' THEN RETURN 'accepted';
    WHEN OTHERS THEN RETURN SQLSTATE;
END;
$$;

WITH cases (test_id, description, expected, statement) AS (
    VALUES
        ('T12', 'Дублікат простого PK', ARRAY['23505'],
         $sql$INSERT INTO public.book (book_id, title) VALUES (1, 'Тест')$sql$),
        ('T13', 'Дублікат складеного PK', ARRAY['23505'],
         $sql$INSERT INTO public.book_author VALUES (4, 5)$sql$),
        ('T14', 'Невідомий автор у зв’язку', ARRAY['23503'],
         $sql$INSERT INTO public.book_author VALUES (4, -1)$sql$),
        ('T15', 'Невідомий читач у позиці', ARRAY['23503'],
         $sql$INSERT INTO public.loan VALUES (900, -1, 5, '2026-11-25', '2026-11-26', NULL)$sql$),
        ('T16', 'Друга відкрита позика тієї самої книги', ARRAY['23505'],
         $sql$INSERT INTO public.loan VALUES (900, 1, 1, '2026-11-25', '2026-11-26', NULL)$sql$),
        ('T17', 'Планова дата раніше за дату видачі', ARRAY['23514'],
         $sql$INSERT INTO public.loan VALUES (900, 1, 5, '2026-11-25', '2026-11-24', NULL)$sql$),
        ('T18', 'NULL замість обов’язкової назви', ARRAY['23502'],
         $sql$INSERT INTO public.book (book_id, title) VALUES (900, NULL)$sql$),
        ('T19', 'Видалення читача з позиками', ARRAY['23001', '23503'],
         $sql$DELETE FROM public.member WHERE member_id = 1$sql$)
), executed AS MATERIALIZED (
    SELECT test_id, description, expected, pg_temp.try_statement(statement) AS actual
    FROM cases
)
INSERT INTO test_results
SELECT test_id, description, actual = ANY (expected), actual
FROM executed;

-- Вставка: читач та автор існують до появи позики чи запису авторства.
INSERT INTO public.member (member_id, first_name, last_name) VALUES (900, 'Тест', 'Читач');
INSERT INTO public.author (author_id, first_name, last_name) VALUES (900, 'Тест', 'Автор');
INSERT INTO test_results (test_id, description, passed)
VALUES ('T20', 'Можна додати читача й автора без дочірніх рядків',
        EXISTS (SELECT FROM public.member WHERE member_id = 900)
        AND EXISTS (SELECT FROM public.author WHERE author_id = 900)
        AND NOT EXISTS (SELECT FROM public.loan WHERE member_id = 900)
        AND NOT EXISTS (SELECT FROM public.book_author WHERE author_id = 900));

-- Оновлення: дві позики книги 1 через JOIN бачать одну виправлену назву.
UPDATE public.book SET title = 'Лісова пісня (уточнена назва)' WHERE book_id = 1;
INSERT INTO test_results (test_id, description, passed)
VALUES ('T21', 'Одне оновлення назви відображається у двох видачах',
        (SELECT array_agg(b.title::text ORDER BY l.loan_id)
         FROM public.loan l JOIN public.book b USING (book_id)
         WHERE b.book_id = 1)
        = ARRAY['Лісова пісня (уточнена назва)', 'Лісова пісня (уточнена назва)']);

-- Видалення єдиної позики читача 4 зберігає його запис.
DELETE FROM public.loan WHERE loan_id = 5;
INSERT INTO test_results (test_id, description, passed)
VALUES ('T22', 'Видалення останньої позики зберігає читача і книгу',
        NOT EXISTS (SELECT FROM public.loan WHERE member_id = 4)
        AND EXISTS (SELECT FROM public.member WHERE member_id = 4)
        AND EXISTS (SELECT FROM public.book WHERE book_id = 4));

SELECT test_id, description, CASE WHEN passed THEN 'PASS' ELSE 'FAIL' END AS status, detail
FROM test_results
ORDER BY test_id;

SELECT count(*) FILTER (WHERE passed) AS passed,
       count(*) FILTER (WHERE NOT passed) AS failed
FROM test_results;

DO $$
BEGIN
    IF (SELECT count(*) FROM test_results WHERE passed) <> 22
       OR EXISTS (SELECT FROM test_results WHERE NOT passed) THEN
        RAISE EXCEPTION 'Lab 5 checks failed';
    END IF;
END;
$$;

ROLLBACK;
