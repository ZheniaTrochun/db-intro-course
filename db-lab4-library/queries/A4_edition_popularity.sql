SELECT e.edition_id,e.title,count(l.loan_id) AS loans
FROM edition e LEFT JOIN copy c USING(edition_id)
LEFT JOIN loan l USING(inventory_number)
GROUP BY e.edition_id,e.title ORDER BY e.edition_id;
