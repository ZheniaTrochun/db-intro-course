SELECT 
    COUNT(*) AS total_books,
    MIN(publication_year) AS oldest_book_year,
    MAX(publication_year) AS newest_book_year,
    ROUND(AVG(publication_year), 0) AS avg_publication_year
FROM Book;

SELECT 
    status, 
    COUNT(*) AS copies_count
FROM BookCopy
GROUP BY status
ORDER BY copies_count DESC;

SELECT 
    category_id, 
    COUNT(*) AS books_in_category
FROM Book
GROUP BY category_id
HAVING COUNT(*) > 1;

SELECT 
    reader_id, 
    COUNT(*) AS total_loans,
    MIN(issue_date) AS first_loan_date,
    MAX(issue_date) AS last_loan_date
FROM Loan
GROUP BY reader_id
HAVING COUNT(*) >= 1;


SELECT 
    b.title AS book_title,
    c.category_name,
    a.author_name,
    b.publication_year
FROM Book b
INNER JOIN Category c ON b.category_id = c.category_id
INNER JOIN Book_Author ba ON b.book_id = ba.book_id
INNER JOIN Author a ON ba.author_id = a.author_id
ORDER BY b.title;

SELECT 
    r.reader_id,
    r.full_name,
    COUNT(l.loan_id) AS loans_count
FROM Reader r
LEFT JOIN Loan l ON r.reader_id = l.reader_id
GROUP BY r.reader_id, r.full_name
ORDER BY loans_count DESC;

SELECT 
    bc.copy_id,
    bc.status,
    l.loan_id,
    l.issue_date,
    l.return_date
FROM BookCopy bc
FULL OUTER JOIN Loan l ON bc.copy_id = l.copy_id
ORDER BY bc.copy_id;

SELECT 
    c.category_name,
    COUNT(DISTINCT b.book_id) AS unique_titles,
    COUNT(bc.copy_id) AS total_physical_copies
FROM Category c
LEFT JOIN Book b ON c.category_id = b.category_id
LEFT JOIN BookCopy bc ON b.book_id = bc.book_id
GROUP BY c.category_name
ORDER BY total_physical_copies DESC;


SELECT 
    title, 
    publication_year
FROM Book
WHERE publication_year > (
    SELECT AVG(publication_year) FROM Book
);

SELECT 
    b.title,
    b.isbn,
    (SELECT COUNT(*) 
     FROM BookCopy bc 
     WHERE bc.book_id = b.book_id AND bc.status = 'available') AS available_copies
FROM Book b
ORDER BY available_copies DESC;

SELECT 
    r.full_name,
    COUNT(l.loan_id) AS total_loans
FROM Reader r
INNER JOIN Loan l ON r.reader_id = l.reader_id
GROUP BY r.reader_id, r.full_name
HAVING COUNT(l.loan_id) >= (
    SELECT AVG(user_loans) 
    FROM (
        SELECT COUNT(*) AS user_loans 
        FROM Loan 
        GROUP BY reader_id
    ) AS sub
);
