-- Q1. Скільки книг у каталозі?
SELECT COUNT(*) AS total_books
FROM book;

-- Q2. Загальна та середня тривалість завершених позик у днях.
SELECT SUM(l.return_date - l.loan_date) AS total_days,
       ROUND(AVG(l.return_date - l.loan_date), 2) AS avg_days
FROM loan AS l
WHERE l.return_date IS NOT NULL;

-- Q3. Кількість видач та перша й остання дати видачі за місяць.
SELECT date_trunc('month', l.loan_date::timestamp)::date AS loan_month,
       COUNT(*) AS loan_count,
       MIN(l.loan_date) AS first_loan_date,
       MAX(l.loan_date) AS last_loan_date
FROM loan AS l
GROUP BY loan_month
ORDER BY loan_month;

-- Q4. Місяці, у яких було щонайменше дві видачі.
SELECT date_trunc('month', l.loan_date::timestamp)::date AS loan_month,
       COUNT(*) AS loan_count,
       MIN(l.loan_date) AS first_loan_date,
       MAX(l.loan_date) AS last_loan_date
FROM loan AS l
GROUP BY loan_month
HAVING COUNT(*) >= 2
ORDER BY loan_month;

-- Q5. Журнал видач із назвами книг та іменами читачів.
SELECT l.loan_id,
       b.title AS book_title,
       m.first_name || ' ' || m.last_name AS reader_name,
       l.loan_date,
       l.return_date
FROM loan AS l
INNER JOIN book AS b ON b.book_id = l.book_id
INNER JOIN member AS m ON m.member_id = l.member_id
ORDER BY l.loan_date, l.loan_id;

-- Q6. Книги, які ще жодного разу не видавали.
SELECT b.book_id, b.title AS book_title
FROM book AS b
LEFT JOIN loan AS l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.book_id;

-- Q7. Видачі та повернення за місяцями, включно з місяцями лише з однією подією.
WITH monthly_issues AS (
    SELECT date_trunc('month', l.loan_date::timestamp)::date AS activity_month,
           COUNT(*) AS issued_count
    FROM loan AS l
    GROUP BY activity_month
), monthly_returns AS (
    SELECT date_trunc('month', l.return_date::timestamp)::date AS activity_month,
           COUNT(*) AS returned_count
    FROM loan AS l
    WHERE l.return_date IS NOT NULL
    GROUP BY activity_month
)
SELECT COALESCE(i.activity_month, r.activity_month) AS activity_month,
       COALESCE(i.issued_count, 0) AS issued_count,
       COALESCE(r.returned_count, 0) AS returned_count
FROM monthly_issues AS i
FULL OUTER JOIN monthly_returns AS r ON r.activity_month = i.activity_month
ORDER BY activity_month;

-- Q8. Кількість позик кожного зареєстрованого читача.
SELECT m.member_id,
       m.first_name || ' ' || m.last_name AS reader_name,
       (SELECT COUNT(*) FROM loan AS l WHERE l.member_id = m.member_id) AS loan_count
FROM member AS m
ORDER BY loan_count DESC, m.member_id;

-- Q9. Завершені позики, що тривали довше за середнє.
SELECT l.loan_id, l.book_id, l.return_date - l.loan_date AS duration_days
FROM loan AS l
WHERE l.return_date IS NOT NULL
  AND l.return_date - l.loan_date > (
      SELECT AVG(completed.return_date - completed.loan_date)
      FROM loan AS completed
      WHERE completed.return_date IS NOT NULL
  )
ORDER BY duration_days DESC, l.loan_id;

-- Q10. Книги з кількістю видач вище середньої по всьому каталогу.
SELECT b.book_id, b.title AS book_title, COUNT(l.loan_id) AS loan_count
FROM book AS b
LEFT JOIN loan AS l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) > (
    SELECT AVG(catalog.loan_count)
    FROM (
        SELECT COUNT(all_loans.loan_id) AS loan_count
        FROM book AS all_books
        LEFT JOIN loan AS all_loans ON all_loans.book_id = all_books.book_id
        GROUP BY all_books.book_id
    ) AS catalog
)
ORDER BY loan_count DESC, b.book_id;

-- Q11. Кількість книг і видач за кожним автором, включно зі співавторами.
SELECT a.author_id,
       a.first_name || ' ' || a.last_name AS author_name,
       COUNT(DISTINCT b.book_id) AS book_count,
       COUNT(l.loan_id) AS loan_count
FROM author AS a
LEFT JOIN book_author AS ba ON ba.author_id = a.author_id
LEFT JOIN book AS b ON b.book_id = ba.book_id
LEFT JOIN loan AS l ON l.book_id = b.book_id
GROUP BY a.author_id, a.first_name, a.last_name
ORDER BY loan_count DESC, a.author_id;

-- Q12. Рейтинг книг за видачами з відкритими позиками та запізненнями.
SELECT b.book_id,
       b.title AS book_title,
       COALESCE(authors.author_count, 0) AS author_count,
       COUNT(l.loan_id) AS loan_count,
       COUNT(l.loan_id) FILTER (WHERE l.return_date IS NULL) AS open_count,
       COUNT(l.loan_id) FILTER (WHERE l.return_date > l.due_date) AS late_return_count,
       ROUND(AVG(l.return_date - l.loan_date), 2) AS avg_completed_days
FROM book AS b
LEFT JOIN (
    SELECT ba.book_id, COUNT(*) AS author_count
    FROM book_author AS ba
    GROUP BY ba.book_id
) AS authors ON authors.book_id = b.book_id
LEFT JOIN loan AS l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title, authors.author_count
ORDER BY loan_count DESC, b.book_id;
