SELECT r.reader_id,to_char(m.month,'YYYY-MM') AS month,count(l.loan_id) AS loans
FROM reader r
CROSS JOIN (VALUES (DATE '2026-09-01'),(DATE '2026-10-01')) AS m(month)
LEFT JOIN loan l ON l.reader_id=r.reader_id
 AND l.issued_on>=m.month AND l.issued_on<m.month+INTERVAL '1 month'
GROUP BY r.reader_id,m.month ORDER BY r.reader_id,m.month;
