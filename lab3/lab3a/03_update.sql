SELECT clientid, fullname, phone
FROM client
WHERE email = 'maria@example.com';

UPDATE client
SET phone = '+380679998877'
WHERE email = 'maria@example.com';

SELECT clientid, fullname, phone
FROM client
WHERE email = 'maria@example.com';

SELECT movieid, title, baseprice
FROM movie
WHERE movieid = 3;
 
UPDATE movie
SET baseprice = 195.00
WHERE movieid = 3;

SELECT movieid, title, baseprice
FROM movie
WHERE movieid = 3;

SELECT ticketid, orderid, showtime
FROM ticket
WHERE ticketid = 3;

UPDATE ticket
SET showtime = '2026-06-11 21:00:00'
WHERE ticketid = 3;

SELECT ticketid, orderid, showtime
FROM ticket
WHERE ticketid = 3;

BEGIN;

SELECT seatid, seattype
FROM seat
WHERE seatid = 1;

UPDATE seat
SET seattype = 'VIP'
WHERE seatid = 1;

SELECT seatid, seattype
FROM seat
WHERE seatid = 1;

ROLLBACK;

SELECT seatid, seattype
FROM seat
WHERE seatid = 1;