-- Лабораторна робота №5: повне створення схеми medical_clinic у фінальному вигляді.
-- Увага: скрипт видаляє та створює заново схему medical_clinic.
-- Для збереження існуючих даних використовуйте migrate_to_3nf.sql замість цього файлу.

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;

DROP SCHEMA IF EXISTS medical_clinic CASCADE;
CREATE SCHEMA medical_clinic;
SET search_path TO medical_clinic, public;

CREATE TABLE patients (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(80) NOT NULL CHECK (btrim(last_name) <> ''),
    date_of_birth DATE NOT NULL CHECK (date_of_birth <= CURRENT_DATE),
    phone VARCHAR(20) NOT NULL CHECK (btrim(phone) <> ''),
    email VARCHAR(254) CHECK (email IS NULL OR btrim(email) <> '')
);

CREATE TABLE doctors (
    doctor_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(80) NOT NULL CHECK (btrim(last_name) <> ''),
    specialization VARCHAR(100) NOT NULL CHECK (btrim(specialization) <> ''),
    phone VARCHAR(20) NOT NULL CHECK (btrim(phone) <> ''),
    email VARCHAR(254) CHECK (email IS NULL OR btrim(email) <> '')
);

CREATE TABLE medications (
    medication_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL CHECK (btrim(name) <> ''),
    active_ingredient VARCHAR(150) NOT NULL CHECK (btrim(active_ingredient) <> ''),
    dosage_form VARCHAR(60) NOT NULL CHECK (btrim(dosage_form) <> ''),
    strength VARCHAR(60) NOT NULL CHECK (btrim(strength) <> '')
);

-- Нова довідникова таблиця для статусів прийомів.
CREATE TABLE appointment_statuses (
    status_code VARCHAR(20) PRIMARY KEY,
    display_name VARCHAR(50) NOT NULL UNIQUE CHECK (btrim(display_name) <> ''),
    description TEXT NOT NULL CHECK (btrim(description) <> ''),
    is_final BOOLEAN NOT NULL
);

CREATE TABLE appointments (
    appointment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    doctor_id INTEGER NOT NULL,
    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,
    reason TEXT NOT NULL CHECK (btrim(reason) <> ''),
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled',
    result TEXT,

    CONSTRAINT fk_appointments_patient
        FOREIGN KEY (patient_id) REFERENCES patients (patient_id) ON DELETE RESTRICT,
    CONSTRAINT fk_appointments_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctors (doctor_id) ON DELETE RESTRICT,
    CONSTRAINT fk_appointments_status
        FOREIGN KEY (status) REFERENCES appointment_statuses (status_code)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_appointment_time CHECK (ends_at > starts_at),
    CONSTRAINT chk_appointment_result CHECK (
        (status = 'completed' AND result IS NOT NULL AND btrim(result) <> '')
        OR (status <> 'completed' AND result IS NULL)
    ),
    CONSTRAINT ex_doctor_appointment_time
        EXCLUDE USING gist (
            doctor_id WITH =,
            tstzrange(starts_at, ends_at, '[)') WITH &&
        ) WHERE (status <> 'cancelled'),
    CONSTRAINT ex_patient_appointment_time
        EXCLUDE USING gist (
            patient_id WITH =,
            tstzrange(starts_at, ends_at, '[)') WITH &&
        ) WHERE (status <> 'cancelled')
);

CREATE TABLE prescriptions (
    prescription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT CHECK (notes IS NULL OR btrim(notes) <> ''),
    CONSTRAINT fk_prescriptions_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointments (appointment_id) ON DELETE RESTRICT
);

CREATE TABLE prescription_items (
    prescription_item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    prescription_id INTEGER NOT NULL,
    medication_id INTEGER NOT NULL,
    dosage VARCHAR(100) NOT NULL CHECK (btrim(dosage) <> ''),
    frequency VARCHAR(100) NOT NULL CHECK (btrim(frequency) <> ''),
    duration_days INTEGER NOT NULL CHECK (duration_days > 0),
    instructions TEXT CHECK (instructions IS NULL OR btrim(instructions) <> ''),
    CONSTRAINT fk_prescription_items_prescription
        FOREIGN KEY (prescription_id) REFERENCES prescriptions (prescription_id) ON DELETE CASCADE,
    CONSTRAINT fk_prescription_items_medication
        FOREIGN KEY (medication_id) REFERENCES medications (medication_id) ON DELETE RESTRICT,
    CONSTRAINT uq_prescription_medication UNIQUE (prescription_id, medication_id)
);

-- Контроль: рецепт можна створити лише для завершеного прийому.
CREATE OR REPLACE FUNCTION medical_clinic.check_prescription_appointment()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    appointment_status VARCHAR(20);
BEGIN
    SELECT status INTO appointment_status
    FROM medical_clinic.appointments
    WHERE appointment_id = NEW.appointment_id;

    IF appointment_status IS DISTINCT FROM 'completed' THEN
        RAISE EXCEPTION 'Рецепт можна створити тільки для завершеного прийому.';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prescription_completed_appointment
BEFORE INSERT OR UPDATE OF appointment_id ON medical_clinic.prescriptions
FOR EACH ROW EXECUTE FUNCTION medical_clinic.check_prescription_appointment();

-- Не дозволяємо змінювати статус завершеного прийому з рецептом.
CREATE OR REPLACE FUNCTION medical_clinic.check_appointment_prescription()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.status <> 'completed'
       AND EXISTS (
           SELECT 1 FROM medical_clinic.prescriptions
           WHERE appointment_id = NEW.appointment_id
       ) THEN
        RAISE EXCEPTION 'Не можна змінити статус прийому, для якого вже є рецепт.';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_appointment_prescription_status
BEFORE UPDATE OF status ON medical_clinic.appointments
FOR EACH ROW EXECUTE FUNCTION medical_clinic.check_appointment_prescription();

-- Кожен збережений рецепт повинен містити хоча б одну позицію.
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

    FOREACH current_id IN ARRAY affected_ids LOOP
        IF current_id IS NOT NULL
           AND EXISTS (
               SELECT 1 FROM medical_clinic.prescriptions
               WHERE prescription_id = current_id
           )
           AND NOT EXISTS (
               SELECT 1 FROM medical_clinic.prescription_items
               WHERE prescription_id = current_id
           ) THEN
            RAISE EXCEPTION 'Рецепт % повинен містити хоча б один медикамент.', current_id;
        END IF;
    END LOOP;
    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_prescription_has_items
AFTER INSERT OR UPDATE ON medical_clinic.prescriptions
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION medical_clinic.check_prescription_items();

CREATE CONSTRAINT TRIGGER trg_prescription_item_not_empty
AFTER DELETE OR UPDATE ON medical_clinic.prescription_items
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION medical_clinic.check_prescription_items();
