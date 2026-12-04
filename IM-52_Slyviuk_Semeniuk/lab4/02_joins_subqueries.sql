-- ЛР4, частина 2: JOIN і підзапити.
-- Перед запуском виконати скрипти ЛР2 (чисті дані).

-- INNER JOIN: хто на яке заняття записаний
SELECT c.first_name, c.last_name, g.name AS class_name, b.status
FROM Booking b
JOIN Client c     ON c.client_id = b.client_id
JOIN GroupClass g ON g.class_id = b.class_id;

-- LEFT JOIN: усі клуби та їхні тренери (клуб без тренерів теж потрапить)
SELECT cl.name AS club, t.first_name, t.last_name
FROM Club cl
LEFT JOIN Trainer t ON t.club_id = cl.club_id;

-- RIGHT JOIN: скільки записів на кожне заняття (включно з заняттями без записів)
SELECT g.name AS class_name, COUNT(b.booking_id) AS bookings
FROM Booking b
RIGHT JOIN GroupClass g ON g.class_id = b.class_id
GROUP BY g.class_id, g.name
ORDER BY bookings DESC;

-- CROSS JOIN: усі можливі пари «клуб — тип абонемента» (шаблон прайс-листа)
SELECT cl.name AS club, t.type
FROM Club cl
CROSS JOIN (SELECT DISTINCT type FROM Membership) t
ORDER BY cl.name, t.type;