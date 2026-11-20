SELECT e.edition_id,e.title,
 (SELECT count(*) FROM copy c WHERE c.edition_id=e.edition_id) AS copies
FROM edition e ORDER BY e.edition_id;
