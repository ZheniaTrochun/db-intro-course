INSERT INTO client (fullname, email, phone)
VALUES ('Тестовий Клієнт', 'temp.client@example.com', '+380990001122');

SELECT clientid, fullname, email
FROM client
WHERE email = 'temp.client@example.com';

DELETE FROM client
WHERE email = 'temp.client@example.com';

SELECT clientid, fullname, email
FROM client
WHERE email = 'temp.client@example.com';

SELECT seatid, hallid, rownumber, seatnumber
FROM seat
WHERE seatid = 5;

DELETE FROM seat
WHERE seatid = 5;

SELECT seatid, hallid, rownumber, seatnumber
FROM seat
WHERE seatid = 5;

SELECT ticketid, orderid, movieid
FROM ticket
WHERE orderid = 4;

DELETE FROM ticket
WHERE orderid = 4;

SELECT ticketid, orderid, movieid
FROM ticket
WHERE orderid = 4;

SELECT 'hall' AS table_name, COUNT(*) AS rows_count FROM hall
UNION ALL SELECT 'seat', COUNT(*) FROM seat
UNION ALL SELECT 'client', COUNT(*) FROM client
UNION ALL SELECT 'movie', COUNT(*) FROM movie
UNION ALL SELECT 'ORDER', COUNT(*) FROM "ORDER"
UNION ALL SELECT 'ticket', COUNT(*) FROM ticket
UNION ALL SELECT 'payment', COUNT(*) FROM payment;