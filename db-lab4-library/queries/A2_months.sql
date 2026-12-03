SELECT to_char(issued_on,'YYYY-MM') AS month,count(*) AS loans
FROM loan GROUP BY to_char(issued_on,'YYYY-MM') ORDER BY month;
