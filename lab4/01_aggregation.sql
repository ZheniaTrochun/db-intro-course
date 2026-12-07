SELECT COUNT(*) AS total_movies,
       MIN(baseprice) AS min_price,
       MAX(baseprice) AS max_price,
       ROUND(AVG(baseprice), 2) AS avg_price
FROM movie;

SELECT COUNT(*) AS payments_count,
       SUM(amount) AS total_paid,
       ROUND(AVG(amount), 2) AS avg_payment
FROM payment;

SELECT seattype,
       COUNT(*) AS seats_count
FROM seat
GROUP BY seattype
ORDER BY seattype;

SELECT m.title,
       COUNT(t.ticketid) AS tickets_sold
FROM movie m
LEFT JOIN ticket t ON m.movieid = t.movieid
GROUP BY m.movieid, m.title
ORDER BY tickets_sold DESC, m.title;

SELECT paymentmethod,
       COUNT(*) AS tx_count,
       SUM(amount) AS total_amount
FROM payment
GROUP BY paymentmethod
HAVING SUM(amount) >= 200.00
ORDER BY total_amount DESC;

SELECT h.hallnumber,
       COUNT(t.ticketid) AS tickets_count
FROM hall h
LEFT JOIN seat s ON h.hallid = s.hallid
LEFT JOIN ticket t ON s.seatid = t.seatid
GROUP BY h.hallid, h.hallnumber
HAVING COUNT(t.ticketid) >= 1
ORDER BY tickets_count DESC;