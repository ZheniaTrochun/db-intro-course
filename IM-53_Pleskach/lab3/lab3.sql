-- =====================================================================
-- Лабораторна робота 3. Маніпулювання даними SQL (OLTP)
-- Тема: Система управління бібліотекою
-- Виконав: Плескач Арсен Олександрович, група ІМ-53
--
-- Скрипт виконується на базі, створеній скриптом lab2.sql (ЛР2).
-- Запити виконуються по порядку: наступні операції залежать від
-- результатів попередніх. Дата "сьогодні" для всіх операцій - 18.12.2026,
-- вона задана явно, щоб результати не залежали від дня запуску.
-- Запити I4 та D4 навмисно завершуються помилкою (перевірка обмежень).
-- =====================================================================
SELECT 'author' AS table_name, count(*) AS rows FROM author
UNION ALL SELECT 'book',        count(*) FROM book
UNION ALL SELECT 'book_author', count(*) FROM book_author
UNION ALL SELECT 'book_copy',   count(*) FROM book_copy
UNION ALL SELECT 'member',      count(*) FROM member
UNION ALL SELECT 'librarian',   count(*) FROM librarian
UNION ALL SELECT 'loan',        count(*) FROM loan;


SELECT b.title, b.publish_year, a.last_name, a.first_name, ba.author_order
FROM book b
JOIN book_author ba ON ba.book_id = b.book_id
JOIN author a      ON a.author_id = ba.author_id
WHERE a.last_name = 'Дяченко'
ORDER BY ba.author_order;

SELECT c.inventory_number, c.condition, c.shelf_location
FROM book_copy c
JOIN book b ON b.book_id = c.book_id
WHERE b.title = 'Захар Беркут'
  AND c.condition <> 'WRITTEN_OFF'
  AND NOT EXISTS (SELECT 1 FROM loan l
                  WHERE l.copy_id = c.copy_id AND l.return_date IS NULL);

SELECT l.loan_id, b.title, c.inventory_number, l.loan_date, l.due_date
FROM loan l
JOIN member m    ON m.member_id = l.member_id
JOIN book_copy c ON c.copy_id = l.copy_id
JOIN book b      ON b.book_id = c.book_id
WHERE m.card_number = 'LB-1001'
  AND l.return_date IS NULL;

SELECT m.last_name || ' ' || m.first_name AS reader,
       m.phone,
       b.title,
       l.due_date,
       DATE '2026-12-18' - l.due_date        AS days_overdue,
       (DATE '2026-12-18' - l.due_date) * 5  AS fine_uah
FROM loan l
JOIN member m    ON m.member_id = l.member_id
JOIN book_copy c ON c.copy_id = l.copy_id
JOIN book b      ON b.book_id = c.book_id
WHERE l.return_date IS NULL
  AND l.due_date < DATE '2026-12-18'
ORDER BY days_overdue DESC;

SELECT card_number, last_name, first_name, phone, email, status
FROM member
WHERE status = 'BLOCKED'
   OR email IS NULL
ORDER BY last_name;

SELECT title, genre, publish_year, publisher
FROM book
WHERE publish_year > 2018
  AND genre IN ('роман', 'фентезі', 'антиутопія')
ORDER BY publish_year, title;


INSERT INTO member (card_number, last_name, first_name, birth_date, phone, email, registration_date)
VALUES ('LB-1006', 'Петренко', 'Іванна', '2005-12-01', '+380631234506', 'i.petrenko@example.com', '2026-12-18')
RETURNING member_id, card_number, last_name, status, registration_date;

BEGIN;

INSERT INTO author (last_name, first_name, middle_name, birth_year, country)
VALUES ('Андрухович', 'Юрій', 'Ігорович', 1960, 'Україна');

INSERT INTO book (title, isbn, publish_year, publisher, page_count, genre)
VALUES ('Московіада', '9786176791874', 2016, 'Видавництво Старого Лева', 304, 'роман');

INSERT INTO book_author (book_id, author_id, author_order)
VALUES ((SELECT book_id FROM book WHERE isbn = '9786176791874'),
        (SELECT author_id FROM author WHERE last_name = 'Андрухович' AND first_name = 'Юрій'),
        1);

INSERT INTO book_copy (book_id, inventory_number, acquisition_date, condition, shelf_location)
SELECT book_id, inv, DATE '2026-12-18', 'NEW', 'Зал 2, стелаж 1'
FROM book, (VALUES ('А-0109'), ('А-0110')) AS v(inv)
WHERE isbn = '9786176791874';

COMMIT;

SELECT b.title, a.last_name, c.inventory_number, c.condition
FROM book b
JOIN book_author ba ON ba.book_id = b.book_id
JOIN author a       ON a.author_id = ba.author_id
JOIN book_copy c    ON c.book_id = b.book_id
WHERE b.isbn = '9786176791874';

INSERT INTO loan (copy_id, member_id, librarian_id, loan_date, due_date)
VALUES ((SELECT copy_id FROM book_copy WHERE inventory_number = 'А-0109'),
        (SELECT member_id FROM member WHERE card_number = 'LB-1002'),
        3,
        DATE '2026-12-18', DATE '2027-01-01')
RETURNING loan_id, copy_id, member_id, loan_date, due_date;

INSERT INTO loan (copy_id, member_id, librarian_id, loan_date, due_date)
VALUES ((SELECT copy_id FROM book_copy WHERE inventory_number = 'А-0109'),
        (SELECT member_id FROM member WHERE card_number = 'LB-1005'),
        1,
        DATE '2026-12-18', DATE '2027-01-01');


SELECT loan_id, due_date, renewal_count
FROM loan
WHERE loan_id = 4 AND return_date IS NULL AND renewal_count = 0;

UPDATE loan
SET due_date      = due_date + 14,
    renewal_count = renewal_count + 1
WHERE loan_id = 4 AND return_date IS NULL AND renewal_count = 0
RETURNING loan_id, due_date, renewal_count;

UPDATE loan
SET return_date = DATE '2026-12-18',
    fine_amount = GREATEST(DATE '2026-12-18' - due_date, 0) * 5
WHERE loan_id = 3 AND return_date IS NULL
RETURNING loan_id, due_date, return_date, fine_amount;

BEGIN;

UPDATE loan
SET return_date = DATE '2026-12-18',
    fine_amount = GREATEST(DATE '2026-12-18' - due_date, 0) * 5
WHERE loan_id = 5 AND return_date IS NULL;

UPDATE member
SET status = 'ACTIVE'
WHERE card_number = 'LB-1004' AND status = 'BLOCKED';

COMMIT;

SELECT m.card_number, m.status, l.loan_id, l.return_date, l.fine_amount
FROM member m
JOIN loan l ON l.member_id = m.member_id
WHERE m.card_number = 'LB-1004';

UPDATE member
SET email   = 'o.lytvyn@example.com',
    address = 'вул. Металістів, 20'
WHERE card_number = 'LB-1003'
RETURNING card_number, last_name, email, address;

BEGIN;

UPDATE book_copy
SET shelf_location = 'Зал 3, стелаж 1'
WHERE book_id = 5;

ROLLBACK;

UPDATE book_copy
SET shelf_location = 'Зал 3, стелаж 1'
WHERE inventory_number = 'А-0107';

SELECT inventory_number, shelf_location
FROM book_copy
WHERE book_id = 5
ORDER BY inventory_number;


DROP TABLE IF EXISTS book_copy_backup, member_backup;

CREATE TABLE book_copy_backup AS SELECT * FROM book_copy;
CREATE TABLE member_backup    AS SELECT * FROM member;

SELECT 'book_copy' AS tbl, count(*) FROM book_copy
UNION ALL SELECT 'book_copy_backup', count(*) FROM book_copy_backup
UNION ALL SELECT 'member', count(*) FROM member
UNION ALL SELECT 'member_backup', count(*) FROM member_backup;

SELECT c.copy_id, c.inventory_number, c.condition,
       (SELECT count(*) FROM loan l WHERE l.copy_id = c.copy_id) AS loans
FROM book_copy c
WHERE c.inventory_number = 'А-0104';

DELETE FROM book_copy
WHERE inventory_number = 'А-0104'
  AND condition = 'WRITTEN_OFF'
  AND NOT EXISTS (SELECT 1 FROM loan WHERE loan.copy_id = book_copy.copy_id)
RETURNING copy_id, inventory_number;

DELETE FROM member
WHERE card_number = 'LB-1006'
  AND NOT EXISTS (SELECT 1 FROM loan WHERE loan.member_id = member.member_id)
RETURNING member_id, card_number, last_name;

SELECT member_id, card_number, last_name FROM member WHERE card_number = 'LB-1006';

DELETE FROM member
WHERE card_number = 'LB-1005';

BEGIN;

DELETE FROM book_copy
WHERE inventory_number = 'А-0110'
  AND NOT EXISTS (SELECT 1 FROM loan WHERE loan.copy_id = book_copy.copy_id);

SELECT c.inventory_number
FROM book_copy c
JOIN book b ON b.book_id = c.book_id
WHERE b.isbn = '9786176791874';

COMMIT;

SELECT 'author' AS table_name, count(*) AS rows FROM author
UNION ALL SELECT 'book',        count(*) FROM book
UNION ALL SELECT 'book_author', count(*) FROM book_author
UNION ALL SELECT 'book_copy',   count(*) FROM book_copy
UNION ALL SELECT 'member',      count(*) FROM member
UNION ALL SELECT 'librarian',   count(*) FROM librarian
UNION ALL SELECT 'loan',        count(*) FROM loan;
