-- =====================================================================
-- Лабораторна робота 4. Аналітичні SQL-запити (OLAP)
-- Тема: Система управління бібліотекою
-- Виконав: Плескач Арсен Олександрович, група ІМ-53
--
-- Запити виконуються на базі, отриманій після скриптів lab2.sql та lab3.sql.
-- Усі запити лише читають дані, тому їх можна запускати в будь-якому
-- порядку і скільки завгодно разів.
-- Опис кожного запиту - у файлі lab4.md.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Базова агрегація однієї таблиці
-- ---------------------------------------------------------------------

SELECT COUNT(*)                  AS books_total,
       MIN(publish_year)         AS oldest_edition,
       MAX(publish_year)         AS newest_edition,
       ROUND(AVG(page_count), 1) AS avg_pages,
       SUM(page_count)           AS pages_total
FROM book;

SELECT COUNT(*)                              AS loans_total,
       COUNT(return_date)                    AS returned,
       COUNT(*) - COUNT(return_date)         AS on_hands,
       SUM(fine_amount)                      AS fines_total,
       MAX(fine_amount)                      AS max_fine,
       ROUND(AVG(return_date - loan_date)
             FILTER (WHERE return_date IS NOT NULL), 1) AS avg_days_kept
FROM loan;

SELECT condition,
       COUNT(*) AS copies
FROM book_copy
GROUP BY condition
ORDER BY copies DESC;


SELECT genre,
       COUNT(*)                  AS books,
       ROUND(AVG(page_count))    AS avg_pages,
       MIN(publish_year)         AS oldest
FROM book
GROUP BY genre
ORDER BY books DESC, genre;

SELECT to_char(date_trunc('month', loan_date), 'YYYY-MM') AS month,
       COUNT(*)            AS loans,
       COUNT(return_date)  AS returned,
       SUM(fine_amount)    AS fines
FROM loan
GROUP BY date_trunc('month', loan_date)
ORDER BY date_trunc('month', loan_date);


SELECT m.card_number,
       m.last_name || ' ' || m.first_name AS reader,
       COUNT(*) AS loans
FROM loan l
JOIN member m ON m.member_id = l.member_id
GROUP BY m.member_id, m.card_number, m.last_name, m.first_name
HAVING COUNT(*) > 1
ORDER BY loans DESC, reader;

SELECT b.title,
       COUNT(l.loan_id)   AS loans,
       SUM(l.fine_amount) AS fines
FROM book b
JOIN book_copy c ON c.book_id = b.book_id
JOIN loan l      ON l.copy_id = c.copy_id
GROUP BY b.book_id, b.title
HAVING SUM(l.fine_amount) > 0
ORDER BY fines DESC;

SELECT l.loan_date,
       m.last_name AS reader,
       b.title,
       c.inventory_number,
       lb.last_name AS issued_by,
       l.return_date
FROM loan l
INNER JOIN member m     ON m.member_id = l.member_id
INNER JOIN book_copy c  ON c.copy_id = l.copy_id
INNER JOIN book b       ON b.book_id = c.book_id
INNER JOIN librarian lb ON lb.librarian_id = l.librarian_id
ORDER BY l.loan_date;

SELECT c.inventory_number,
       b.title,
       c.condition,
       c.shelf_location
FROM book_copy c
JOIN book b      ON b.book_id = c.book_id
LEFT JOIN loan l ON l.copy_id = c.copy_id
WHERE l.loan_id IS NULL;

SELECT c.inventory_number,
       b.title,
       COALESCE(m.last_name, 'на полиці') AS holder,
       l.due_date
FROM loan l
JOIN member m ON m.member_id = l.member_id
RIGHT JOIN book_copy c ON c.copy_id = l.copy_id AND l.return_date IS NULL
JOIN book b ON b.book_id = c.book_id
ORDER BY c.inventory_number;

SELECT COALESCE(i.month, r.month) AS month,
       COALESCE(i.issued, 0)      AS issued,
       COALESCE(r.returned, 0)    AS returned
FROM (SELECT to_char(loan_date, 'YYYY-MM') AS month, COUNT(*) AS issued
      FROM loan GROUP BY 1) i
FULL JOIN
     (SELECT to_char(return_date, 'YYYY-MM') AS month, COUNT(*) AS returned
      FROM loan WHERE return_date IS NOT NULL GROUP BY 1) r
  ON r.month = i.month
ORDER BY month;

SELECT lb.last_name || ' ' || lb.first_name AS librarian,
       lb.position,
       COUNT(l.loan_id)                             AS loans,
       ROUND(100.0 * COUNT(l.loan_id) / t.total, 1) AS share_pct
FROM librarian lb
LEFT JOIN loan l ON l.librarian_id = lb.librarian_id
CROSS JOIN (SELECT COUNT(*) AS total FROM loan) t
GROUP BY lb.librarian_id, lb.last_name, lb.first_name, lb.position, t.total
ORDER BY loans DESC;

SELECT a.last_name || ' ' || a.first_name AS author,
       COUNT(l.loan_id)             AS loans,
       COUNT(DISTINCT l.member_id)  AS readers
FROM author a
JOIN book_author ba ON ba.author_id = a.author_id
JOIN book_copy c    ON c.book_id = ba.book_id
JOIN loan l         ON l.copy_id = c.copy_id
GROUP BY a.author_id, a.last_name, a.first_name
ORDER BY loans DESC, author;

SELECT m.card_number,
       m.last_name,
       m.status,
       COUNT(l.loan_id)                                      AS loans,
       COUNT(l.loan_id) FILTER (WHERE l.return_date IS NULL) AS on_hands,
       COALESCE(SUM(l.fine_amount), 0)                       AS fines_paid,
       MAX(l.loan_date)                                      AS last_loan
FROM member m
LEFT JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id, m.card_number, m.last_name, m.status
ORDER BY m.card_number;


SELECT b.title,
       (SELECT COUNT(*) FROM book_copy c
        WHERE c.book_id = b.book_id)                       AS copies,
       (SELECT COUNT(*) FROM book_copy c
        JOIN loan l ON l.copy_id = c.copy_id
        WHERE c.book_id = b.book_id AND l.return_date IS NULL) AS on_loan
FROM book b
ORDER BY b.title;

SELECT title, page_count
FROM book
WHERE page_count > (SELECT AVG(page_count) FROM book)
ORDER BY page_count DESC;

SELECT card_number, last_name, first_name
FROM member
WHERE member_id IN (SELECT l.member_id
                    FROM loan l
                    JOIN book_copy c ON c.copy_id = l.copy_id
                    JOIN book b      ON b.book_id = c.book_id
                    WHERE b.genre = 'роман')
ORDER BY last_name;

SELECT lb.last_name,
       COUNT(*) AS loans
FROM loan l
JOIN librarian lb ON lb.librarian_id = l.librarian_id
GROUP BY lb.librarian_id, lb.last_name
HAVING COUNT(*) > (SELECT COUNT(*)::numeric / COUNT(DISTINCT librarian_id)
                   FROM loan);
