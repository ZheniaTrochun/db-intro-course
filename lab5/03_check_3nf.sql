SELECT 'hall_type' AS table_name, COUNT(*) AS rows_count FROM hall_type
UNION ALL SELECT 'hall',      COUNT(*) FROM hall
UNION ALL SELECT 'seat',      COUNT(*) FROM seat
UNION ALL SELECT 'client',    COUNT(*) FROM client
UNION ALL SELECT 'movie',     COUNT(*) FROM movie
UNION ALL SELECT 'ORDER',     COUNT(*) FROM "ORDER"
UNION ALL SELECT 'ticket',    COUNT(*) FROM ticket
UNION ALL SELECT 'payment',   COUNT(*) FROM payment;

SELECT clientid,
       TRIM(CONCAT_WS(' ', last_name, first_name, middle_name)) AS full_name,
       email,
       phone
FROM client
ORDER BY clientid;

SELECT h.hallid,
       h.hallnumber,
       ht.type_name,
       ht.description,
       h.totalseats
FROM hall h
JOIN hall_type ht ON h.hall_type_id = ht.hall_type_id
ORDER BY h.hallid;

SELECT m.title AS movietitle,
       COUNT(t.ticketid) AS totaltickets
FROM movie m
LEFT JOIN ticket t ON m.movieid = t.movieid
GROUP BY m.movieid, m.title
ORDER BY totaltickets DESC, m.title;

-- INSERT INTO hall (hall_type_id, hallnumber, totalseats) VALUES (99, 'Зал 9', 20);
-- INSERT INTO seat (hallid, rownumber, seatnumber, seattype) VALUES (1, 1, 5, 'Standard');
-- INSERT INTO ticket (orderid, movieid, seatid, showtime) VALUES (1, 1, 1, '2026-06-10 18:00:00');