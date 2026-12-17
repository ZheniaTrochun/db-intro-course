SELECT r.reader_id,count(l.loan_id) AS loans
FROM reader r LEFT JOIN loan l USING(reader_id)
GROUP BY r.reader_id
HAVING count(l.loan_id) > (
 SELECT avg(x.loans) FROM (
   SELECT count(l2.loan_id) AS loans FROM reader r2
   LEFT JOIN loan l2 USING(reader_id) GROUP BY r2.reader_id
 ) x
)
ORDER BY r.reader_id;
