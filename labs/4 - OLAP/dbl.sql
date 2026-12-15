-- Загальна кількість об'єктів нерухомості
SELECT COUNT(*) AS property_count
FROM property;

-- Загальна сума оренди за договорами
SELECT SUM(rental_amount) AS total_rent
FROM lease_agreement;

-- Середня, мінімальна та максимальна сума оренди
SELECT ROUND(AVG(rental_amount), 2) AS avg_rent,
       MIN(rental_amount) AS min_rent,
       MAX(rental_amount) AS max_rent
FROM lease_agreement;

-- Статуси, за якими є більше однієї заявки
SELECT status, COUNT(*) AS application_count
FROM application
GROUP BY status
HAVING COUNT(*) > 1;