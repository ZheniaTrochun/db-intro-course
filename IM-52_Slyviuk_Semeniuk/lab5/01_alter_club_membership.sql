-- ЛР5, частина 1: нормалізація Club (1НФ) і Membership (3НФ).
-- Запускати на базі з ЛР2 (після скриптів ЛР2).

-- 1НФ: Club.address містить два значення (місто + вулиця) -> розділяємо
ALTER TABLE Club ADD COLUMN city VARCHAR(50);

UPDATE Club
SET city    = split_part(address, ', ', 1),
    address = split_part(address, ', ', 2);

ALTER TABLE Club ALTER COLUMN city SET NOT NULL;

SELECT * FROM Club;