SELECT movieid, title, baseprice
FROM movie
WHERE baseprice > (SELECT AVG(baseprice) FROM movie)
ORDER BY baseprice DESC;

SELECT clientid, fullname, email
FROM client
WHERE clientid IN (SELECT DISTINCT clientid FROM "ORDER")
ORDER BY clientid;

SELECT clientid, fullname, email
FROM client
WHERE clientid NOT IN (
    SELECT DISTINCT o.clientid
    FROM "ORDER" o
    JOIN payment p ON o.orderid = p.orderid
)
ORDER BY clientid;

SELECT m.title,
       m.baseprice,
       (SELECT COUNT(*) FROM ticket t WHERE t.movieid = m.movieid) AS tickets_count
FROM movie m
ORDER BY tickets_count DESC, m.title;

SELECT genre,
       ROUND(AVG(baseprice), 2) AS avg_genre_price
FROM movie
GROUP BY genre
HAVING AVG(baseprice) > (SELECT AVG(baseprice) FROM movie)
ORDER BY avg_genre_price DESC;

SELECT ROUND(AVG(hall_tickets), 2) AS avg_tickets_per_hall
FROM (
    SELECT h.hallid, COUNT(t.ticketid) AS hall_tickets
    FROM hall h
    LEFT JOIN seat s ON h.hallid = s.hallid
    LEFT JOIN ticket t ON s.seatid = t.seatid
    GROUP BY h.hallid
) sub;