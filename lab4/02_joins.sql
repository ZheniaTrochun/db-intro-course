SELECT t.ticketid,
       c.fullname AS client_name,
       m.title AS movie_title,
       h.hallnumber,
       s.rownumber,
       s.seatnumber,
       t.showtime
FROM ticket t
INNER JOIN "ORDER" o ON t.orderid = o.orderid
INNER JOIN client c ON o.clientid = c.clientid
INNER JOIN movie m ON t.movieid = m.movieid
INNER JOIN seat s ON t.seatid = s.seatid
INNER JOIN hall h ON s.hallid = h.hallid
ORDER BY t.ticketid;

SELECT c.clientid,
       c.fullname,
       o.orderid,
       p.amount,
       p.paymentmethod
FROM client c
LEFT JOIN "ORDER" o ON c.clientid = o.clientid
LEFT JOIN payment p ON o.orderid = p.orderid
ORDER BY c.clientid, o.orderid;

SELECT h.hallnumber,
       s.seatid,
       s.rownumber,
       s.seatnumber,
       s.seattype
FROM hall h
RIGHT JOIN seat s ON h.hallid = s.hallid
ORDER BY h.hallnumber, s.rownumber, s.seatnumber;

SELECT COALESCE(m.title, 'Без фільму') AS movie_title,
       COUNT(t.ticketid) AS tickets_count
FROM movie m
FULL JOIN ticket t ON m.movieid = t.movieid
GROUP BY m.movieid, m.title
ORDER BY movie_title;

SELECT m.title AS movie_title,
       h.hallnumber,
       m.baseprice
FROM movie m
CROSS JOIN hall h
ORDER BY m.title, h.hallnumber;