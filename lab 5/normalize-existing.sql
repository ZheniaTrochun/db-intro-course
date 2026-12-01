BEGIN;

-- 1НФ
ALTER TABLE booking ADD COLUMN equipment_ids INTEGER[];

UPDATE booking
SET equipment_ids = ARRAY[1, 3]
WHERE booking_id = 1;

SELECT booking_id, equipment_ids
FROM booking
WHERE booking_id = 1;

ALTER TABLE booking DROP COLUMN equipment_ids;

SELECT booking_equipment.booking_id, equipment.item_name, booking_equipment.quantity
FROM booking_equipment
INNER JOIN equipment ON booking_equipment.equipment_id = equipment.equipment_id
WHERE booking_equipment.booking_id = 1
ORDER BY equipment.equipment_id;

-- 2НФ
ALTER TABLE booking_equipment ADD COLUMN item_name VARCHAR(50);

UPDATE booking_equipment
SET item_name = equipment.item_name
FROM equipment
WHERE booking_equipment.equipment_id = equipment.equipment_id;

UPDATE equipment
SET item_name = 'Ракетка Head Pro'
WHERE equipment_id = 1;

SELECT booking_equipment.booking_id, booking_equipment.equipment_id,
       booking_equipment.item_name AS old_name,
       equipment.item_name AS current_name
FROM booking_equipment
INNER JOIN equipment ON booking_equipment.equipment_id = equipment.equipment_id
ORDER BY booking_equipment.booking_id, booking_equipment.equipment_id;

ALTER TABLE booking_equipment DROP COLUMN item_name;

-- 3НФ
ALTER TABLE booking ADD COLUMN court_name VARCHAR(15);

UPDATE booking
SET court_name = court.court_name
FROM court
WHERE booking.court_id = court.court_id;

UPDATE court
SET court_name = 'Корт 3 VIP'
WHERE court_id = 3;

SELECT booking.booking_id, booking.court_id,
       booking.court_name AS old_name,
       court.court_name AS current_name
FROM booking
INNER JOIN court ON booking.court_id = court.court_id
ORDER BY booking.booking_id;

ALTER TABLE booking DROP COLUMN court_name;

ROLLBACK;
