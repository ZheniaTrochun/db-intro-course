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

-- Нерухомість та її власники
SELECT p.adress, o.full_name
FROM property p
INNER JOIN property_owner o ON p.owner_id = o.owner_id;

-- Нерухомість та договори оренди
SELECT p.adress, l.rental_amount
FROM property p
LEFT JOIN lease_agreement l ON p.property_id = l.property_id;

-- Кількість договорів та сума оренди по орендарях
SELECT t.full_name,
       COUNT(l.lease_id) AS lease_count,
       COALESCE(SUM(l.rental_amount), 0) AS total_rent
FROM lease_agreement l
RIGHT JOIN tenant t ON l.tenant_id = t.tenant_id
GROUP BY t.tenant_id, t.full_name;

-- Договори з орендою вище середньої
SELECT lease_id, rental_amount
FROM lease_agreement
WHERE rental_amount > (
    SELECT AVG(rental_amount)
    FROM lease_agreement
);

-- Кількість заявок кожного орендаря
SELECT t.full_name,
       (SELECT COUNT(*)
        FROM application a
        WHERE a.tenant_id = t.tenant_id) AS application_count
FROM tenant t;

-- Власники з кількістю об'єктів вище середньої
SELECT owner_id, COUNT(*) AS property_count
FROM property
GROUP BY owner_id
HAVING COUNT(*) > (
    SELECT COUNT(*)::numeric / COUNT(DISTINCT owner_id)
    FROM property
);
