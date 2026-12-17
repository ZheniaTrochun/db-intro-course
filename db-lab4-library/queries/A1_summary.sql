SELECT count(*) AS total, count(returned_on) AS returned,
       count(*) FILTER (WHERE returned_on IS NULL) AS active,
       sum(returned_on-issued_on) AS total_days,
       round(avg(returned_on-issued_on),3) AS avg_days,
       min(returned_on-issued_on) AS min_days,
       max(returned_on-issued_on) AS max_days
FROM loan;
