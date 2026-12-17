-- Лабораторна робота №2
-- Система обліку амбулаторних прийомів
-- Скрипт створює окрему схему medical_clinic.
-- Повторний запуск видаляє та створює заново тільки цю схему.

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;

DROP SCHEMA IF EXISTS medical_clinic CASCADE;
CREATE SCHEMA medical_clinic;

SET search_path TO medical_clinic, public;


-- 1. Пацієнти
CREATE TABLE patients (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL
        CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(80) NOT NULL
        CHECK (btrim(last_name) <> ''),
    date_of_birth DATE NOT NULL
        CHECK (date_of_birth <= CURRENT_DATE),
    phone VARCHAR(20) NOT NULL
        CHECK (btrim(phone) <> ''),
    email VARCHAR(254)
        CHECK (email IS NULL OR btrim(email) <> '')
);


-- 2. Лікарі
CREATE TABLE doctors (
    doctor_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL
        CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(80) NOT NULL
        CHECK (btrim(last_name) <> ''),
    specialization VARCHAR(100) NOT NULL
        CHECK (btrim(specialization) <> ''),
    phone VARCHAR(20) NOT NULL
        CHECK (btrim(phone) <> ''),
    email VARCHAR(254)
        CHECK (email IS NULL OR btrim(email) <> '')
);


-- 3. Медикаменти
CREATE TABLE medications (
    medication_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL
        CHECK (btrim(name) <> ''),
    active_ingredient VARCHAR(150) NOT NULL
        CHECK (btrim(active_ingredient) <> ''),
    dosage_form VARCHAR(60) NOT NULL
        CHECK (btrim(dosage_form) <> ''),
    strength VARCHAR(60) NOT NULL
        CHECK (btrim(strength) <> '')
);


-- 4. Амбулаторні прийоми
CREATE TABLE appointments (
    appointment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    doctor_id INTEGER NOT NULL,
    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,
    reason TEXT NOT NULL
        CHECK (btrim(reason) <> ''),
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled'
        CHECK (status IN ('scheduled', 'completed', 'cancelled', 'no_show')),
    result TEXT,

    CONSTRAINT fk_appointments_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients (patient_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_appointments_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES doctors (doctor_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_appointment_time
        CHECK (ends_at > starts_at),

    CONSTRAINT chk_appointment_result
        CHECK (
            (status = 'completed' AND result IS NOT NULL AND btrim(result) <> '')
            OR
            (status <> 'completed' AND result IS NULL)
        ),

    -- Прийоми одного лікаря не повинні перетинатися.
    -- Скасовані прийоми не блокують час.
    CONSTRAINT ex_doctor_appointment_time
        EXCLUDE USING gist (
            doctor_id WITH =,
            tstzrange(starts_at, ends_at, '[)') WITH &&
        )
        WHERE (status <> 'cancelled'),

    -- Один пацієнт не може бути записаний на два прийоми одночасно.
    CONSTRAINT ex_patient_appointment_time
        EXCLUDE USING gist (
            patient_id WITH =,
            tstzrange(starts_at, ends_at, '[)') WITH &&
        )
        WHERE (status <> 'cancelled')
);


-- 5. Рецепти
CREATE TABLE prescriptions (
    prescription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
        CHECK (notes IS NULL OR btrim(notes) <> ''),

    CONSTRAINT fk_prescriptions_appointment
        FOREIGN KEY (appointment_id)
        REFERENCES appointments (appointment_id)
        ON DELETE RESTRICT
);


-- 6. Позиції рецептів
CREATE TABLE prescription_items (
    prescription_item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    prescription_id INTEGER NOT NULL,
    medication_id INTEGER NOT NULL,
    dosage VARCHAR(100) NOT NULL
        CHECK (btrim(dosage) <> ''),
    frequency VARCHAR(100) NOT NULL
        CHECK (btrim(frequency) <> ''),
    duration_days INTEGER NOT NULL
        CHECK (duration_days > 0),
    instructions TEXT
        CHECK (instructions IS NULL OR btrim(instructions) <> ''),

    CONSTRAINT fk_prescription_items_prescription
        FOREIGN KEY (prescription_id)
        REFERENCES prescriptions (prescription_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_prescription_items_medication
        FOREIGN KEY (medication_id)
        REFERENCES medications (medication_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_prescription_medication
        UNIQUE (prescription_id, medication_id)
);


-- 7. Перевірка, що рецепт створюється лише для завершеного прийому
CREATE OR REPLACE FUNCTION medical_clinic.check_prescription_appointment()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    appointment_status VARCHAR(20);
BEGIN
    SELECT status
    INTO appointment_status
    FROM medical_clinic.appointments
    WHERE appointment_id = NEW.appointment_id;

    IF appointment_status IS DISTINCT FROM 'completed' THEN
        RAISE EXCEPTION
            'Рецепт можна створити тільки для завершеного прийому.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prescription_completed_appointment
BEFORE INSERT OR UPDATE OF appointment_id
ON medical_clinic.prescriptions
FOR EACH ROW
EXECUTE FUNCTION medical_clinic.check_prescription_appointment();


-- 8. Не дозволяємо змінити статус прийому, якщо для нього вже є рецепт
CREATE OR REPLACE FUNCTION medical_clinic.check_appointment_prescription()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.status <> 'completed'
       AND EXISTS (
           SELECT 1
           FROM medical_clinic.prescriptions
           WHERE appointment_id = NEW.appointment_id
       )
    THEN
        RAISE EXCEPTION
            'Не можна змінити статус прийому, для якого вже є рецепт.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_appointment_prescription_status
BEFORE UPDATE OF status
ON medical_clinic.appointments
FOR EACH ROW
EXECUTE FUNCTION medical_clinic.check_appointment_prescription();


-- 9. Перевірка, що кожен збережений рецепт має хоча б одну позицію
-- Перевірка відкладена до завершення транзакції, тому рецепт і його позиції
-- можна додати послідовно в межах одного BEGIN ... COMMIT.
CREATE OR REPLACE FUNCTION medical_clinic.check_prescription_items()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    affected_ids INTEGER[];
    current_id INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'prescriptions' THEN
        affected_ids := ARRAY[NEW.prescription_id];
    ELSIF TG_OP = 'DELETE' THEN
        affected_ids := ARRAY[OLD.prescription_id];
    ELSIF TG_OP = 'UPDATE' THEN
        affected_ids := ARRAY[OLD.prescription_id, NEW.prescription_id];
    ELSE
        affected_ids := ARRAY[NEW.prescription_id];
    END IF;

    FOREACH current_id IN ARRAY affected_ids
    LOOP
        IF current_id IS NOT NULL
           AND EXISTS (
               SELECT 1
               FROM medical_clinic.prescriptions
               WHERE prescription_id = current_id
           )
           AND NOT EXISTS (
               SELECT 1
               FROM medical_clinic.prescription_items
               WHERE prescription_id = current_id
           )
        THEN
            RAISE EXCEPTION
                'Рецепт % повинен містити хоча б один медикамент.',
                current_id;
        END IF;
    END LOOP;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_prescription_has_items
AFTER INSERT OR UPDATE
ON medical_clinic.prescriptions
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION medical_clinic.check_prescription_items();

CREATE CONSTRAINT TRIGGER trg_prescription_item_not_empty
AFTER DELETE OR UPDATE
ON medical_clinic.prescription_items
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION medical_clinic.check_prescription_items();
