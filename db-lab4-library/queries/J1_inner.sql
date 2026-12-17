SELECT l.loan_id,r.reader_id,r.given_name,e.title,l.inventory_number
FROM loan l INNER JOIN reader r USING(reader_id)
INNER JOIN copy c USING(inventory_number) INNER JOIN edition e USING(edition_id)
ORDER BY l.loan_id;
