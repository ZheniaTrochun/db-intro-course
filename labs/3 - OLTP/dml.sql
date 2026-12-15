-- Всі об'єкти нерухомості
SELECT * FROM property;

-- Заявки в обробці
SELECT * FROM application
WHERE status = 'в обробці';

-- Договори із сумою оренди понад 14000 грн
SELECT lease_id, rental_amount
FROM lease_agreement
WHERE rental_amount > 14000;