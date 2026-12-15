-- Всі об'єкти нерухомості
SELECT * FROM property;

-- Заявки в обробці
SELECT * FROM application
WHERE status = 'в обробці';

-- Договори із сумою оренди понад 14000 грн
SELECT lease_id, rental_amount
FROM lease_agreement
WHERE rental_amount > 14000;

-- Додавання нової заявки
INSERT INTO application (tenant_id, property_id, submission_date, status)
VALUES (3, 4, '2026-12-15', 'в обробці');

-- Перевірка доданої заявки
SELECT * FROM application;

-- Зміна статусу заявки
UPDATE application
SET status = 'відхилено'
WHERE application_id = 5;

-- Перевірка змін
SELECT * FROM application;

-- Видалення відхиленої заявки
DELETE FROM application
WHERE application_id = 5 AND status = 'відхилено';

-- Перевірка видалення
SELECT * FROM application;