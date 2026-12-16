-- 1НФ: таблиця client, розділяємо ПІБ
ALTER TABLE client ADD COLUMN last_name VARCHAR(50);
ALTER TABLE client ADD COLUMN first_name VARCHAR(50);
ALTER TABLE client ADD COLUMN middle_name VARCHAR(50);

UPDATE client
SET last_name   = split_part(full_name, ' ', 1),
    first_name  = split_part(full_name, ' ', 2),
    middle_name = NULLIF(split_part(full_name, ' ', 3), '');

ALTER TABLE client ALTER COLUMN last_name SET NOT NULL;
ALTER TABLE client ALTER COLUMN first_name SET NOT NULL;
ALTER TABLE client DROP COLUMN full_name;

-- 3НФ: конфігурація комп'ютерів переїжджає з computer в zone
ALTER TABLE zone ADD COLUMN cpu VARCHAR(50);
ALTER TABLE zone ADD COLUMN gpu VARCHAR(50);
ALTER TABLE zone ADD COLUMN ram_gb INTEGER;

UPDATE zone
SET cpu = c.cpu, gpu = c.gpu, ram_gb = c.ram_gb
FROM (SELECT DISTINCT zone_id, cpu, gpu, ram_gb FROM computer) c
WHERE c.zone_id = zone.zone_id;

ALTER TABLE zone ALTER COLUMN cpu SET NOT NULL;
ALTER TABLE zone ALTER COLUMN gpu SET NOT NULL;
ALTER TABLE zone ALTER COLUMN ram_gb SET NOT NULL;
ALTER TABLE zone ADD CONSTRAINT chk_zone_ram CHECK (ram_gb > 0);

ALTER TABLE computer DROP COLUMN cpu;
ALTER TABLE computer DROP COLUMN gpu;
ALTER TABLE computer DROP COLUMN ram_gb;
