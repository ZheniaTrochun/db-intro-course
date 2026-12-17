SELECT reader_id,count(*) AS loans FROM loan
GROUP BY reader_id HAVING count(*)>=2 ORDER BY reader_id;
