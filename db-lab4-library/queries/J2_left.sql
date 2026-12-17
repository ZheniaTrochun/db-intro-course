SELECT r.reader_id,r.given_name,r.family_name,count(l.loan_id) AS loans
FROM reader r LEFT JOIN loan l USING(reader_id)
GROUP BY r.reader_id,r.given_name,r.family_name ORDER BY r.reader_id;
