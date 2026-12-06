SELECT clientid, fullname, email, phone
FROM client
ORDER BY clientid;

SELECT clientid, fullname, phone
FROM client
WHERE email = 'maria@example.com';

SELECT movieid, title, genre, releaseyear, baseprice
FROM movie
WHERE baseprice >= 200.00
ORDER BY baseprice DESC;

SELECT s.seatid, h.hallnumber, s.rownumber, s.seatnumber, s.seattype
FROM seat s
JOIN hall h ON s.hallid = h.hallid
WHERE s.seattype = 'VIP' OR s.seattype = 'Comfort'
ORDER BY s.seatid;

SELECT t.ticketid, c.fullname, m.title, t.showtime
FROM ticket t
JOIN "ORDER" o ON t.orderid = o.orderid
JOIN client c ON o.clientid = c.clientid
JOIN movie m ON t.movieid = m.movieid
WHERE c.email = 'yosip@example.com'
ORDER BY t.ticketid;

SELECT o.orderid, o.orderdate, p.amount, p.paymentmethod
FROM "ORDER" o
LEFT JOIN payment p ON o.orderid = p.orderid
WHERE o.clientid = 1
ORDER BY o.orderid;

SELECT movieid, title, genre, baseprice
FROM movie
WHERE genre ILIKE '%психологічний%'
ORDER BY movieid;