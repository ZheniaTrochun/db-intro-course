INSERT INTO client (fullname, email, phone)
VALUES ('Олена Ковальчук', 'olena.kovalchuk@example.com', '+380931110011');

SELECT clientid, fullname, email, phone
FROM client
WHERE email = 'olena.kovalchuk@example.com';

INSERT INTO movie (title, genre, releaseyear, baseprice)
VALUES ('Інтерстеллар', 'наукова фантастика', 2014, 220.00);

SELECT movieid, title, genre, releaseyear, baseprice
FROM movie
WHERE title = 'Інтерстеллар';

INSERT INTO seat (hallid, rownumber, seatnumber, seattype)
VALUES (1, 1, 7, 'Standard');

SELECT seatid, hallid, rownumber, seatnumber, seattype
FROM seat
WHERE hallid = 1 AND rownumber = 1 AND seatnumber = 7;

INSERT INTO hall (hallnumber, totalseats)
VALUES ('Зал 4 (4DX)', 48);

SELECT hallid, hallnumber, totalseats
FROM hall
WHERE hallnumber = 'Зал 4 (4DX)';

BEGIN;

INSERT INTO "ORDER" (clientid)
VALUES (4);

INSERT INTO ticket (orderid, movieid, seatid, showtime)
VALUES (4, 4, 5, '2026-06-15 19:30:00');

INSERT INTO payment (orderid, amount, paymentmethod)
VALUES (4, 220.00, 'Apple Pay');

COMMIT;

SELECT o.orderid, c.fullname, m.title, t.showtime, p.amount, p.paymentmethod
FROM "ORDER" o
JOIN client c ON o.clientid = c.clientid
JOIN ticket t ON t.orderid = o.orderid
JOIN movie m ON t.movieid = m.movieid
LEFT JOIN payment p ON p.orderid = o.orderid
WHERE o.orderid = 4;