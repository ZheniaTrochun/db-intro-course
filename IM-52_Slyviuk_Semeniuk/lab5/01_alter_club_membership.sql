-- ЛР5, частина 1: нормалізація Club (1НФ) і Membership (3НФ).
-- Запускати на базі з ЛР2 (після скриптів ЛР2).

-- 1НФ: Club.address містить два значення (місто + вулиця) -> розділяємо
ALTER TABLE Club ADD COLUMN city VARCHAR(50);

UPDATE Club
SET city    = split_part(address, ', ', 1),
    address = split_part(address, ', ', 2);

ALTER TABLE Club ALTER COLUMN city SET NOT NULL;

SELECT * FROM Club;

-- 3НФ: у Membership ціна залежить від (club_id, type), а не від membership_id
-- Виносимо тарифи в окрему таблицю Tariff
CREATE TABLE Tariff (
    tariff_id SERIAL PRIMARY KEY,
    club_id   INTEGER NOT NULL REFERENCES Club(club_id),
    type      VARCHAR(20) NOT NULL CHECK (type IN ('monthly', 'quarterly', 'yearly')),
    price     NUMERIC(8,2) NOT NULL CHECK (price > 0),
    UNIQUE (club_id, type)
);

-- Переносимо наявні тарифи з абонементів
INSERT INTO Tariff (club_id, type, price)
SELECT DISTINCT club_id, type, price
FROM Membership
ORDER BY club_id, type;

-- Абонемент тепер посилається на тариф
ALTER TABLE Membership ADD COLUMN tariff_id INTEGER REFERENCES Tariff(tariff_id);

UPDATE Membership m
SET tariff_id = t.tariff_id
FROM Tariff t
WHERE t.club_id = m.club_id AND t.type = m.type;

ALTER TABLE Membership ALTER COLUMN tariff_id SET NOT NULL;

ALTER TABLE Membership
    DROP COLUMN club_id,
    DROP COLUMN type,
    DROP COLUMN price;

SELECT * FROM Tariff;
SELECT * FROM Membership;