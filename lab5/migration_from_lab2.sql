CREATE TABLE IF NOT EXISTS hall_type (
    hall_type_id SERIAL PRIMARY KEY,
    type_name    VARCHAR(50) NOT NULL UNIQUE,
    description  TEXT
);

INSERT INTO hall_type (type_name, description)
VALUES
    ('2D',  'Стандартний цифровий формат показу'),
    ('3D',  'Формат об''ємного зображення'),
    ('VIP', 'Збільшена відстань між рядами та підвищений комфорт')
ON CONFLICT (type_name) DO NOTHING;

ALTER TABLE hall ADD COLUMN hall_type_id INTEGER;

UPDATE hall
SET hall_type_id = CASE
    WHEN hallnumber ILIKE '%VIP%' THEN (SELECT hall_type_id FROM hall_type WHERE type_name = 'VIP')
    WHEN hallnumber ILIKE '%3D%'  THEN (SELECT hall_type_id FROM hall_type WHERE type_name = '3D')
    ELSE (SELECT hall_type_id FROM hall_type WHERE type_name = '2D')
END;

ALTER TABLE hall ALTER COLUMN hall_type_id SET NOT NULL;
ALTER TABLE hall ADD CONSTRAINT fk_hall_hall_type
    FOREIGN KEY (hall_type_id) REFERENCES hall_type(hall_type_id);
ALTER TABLE hall ADD CONSTRAINT uq_hall_number UNIQUE (hallnumber);

ALTER TABLE seat ADD CONSTRAINT uq_seat_hall_row_num
    UNIQUE (hallid, rownumber, seatnumber);

ALTER TABLE client ADD COLUMN last_name VARCHAR(50);
ALTER TABLE client ADD COLUMN first_name VARCHAR(50);
ALTER TABLE client ADD COLUMN middle_name VARCHAR(50);
ALTER TABLE client ADD COLUMN registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;

UPDATE client
SET last_name   = split_part(fullname, ' ', 1),
    first_name  = NULLIF(split_part(fullname, ' ', 2), ''),
    middle_name = NULLIF(split_part(fullname, ' ', 3), '');

UPDATE client
SET first_name = last_name
WHERE first_name IS NULL;

ALTER TABLE client ALTER COLUMN last_name SET NOT NULL;
ALTER TABLE client ALTER COLUMN first_name SET NOT NULL;
ALTER TABLE client DROP COLUMN fullname;

ALTER TABLE ticket ADD CONSTRAINT uq_ticket_seat_showtime
    UNIQUE (seatid, showtime);