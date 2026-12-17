-- Лабораторна робота №3
-- DML та OLTP-операції для системи обліку амбулаторних прийомів
-- Запускати після лабораторної роботи №2.
-- Усі зміни тестового пацієнта виконуються в транзакції та скасовуються через ROLLBACK.

SET search_path TO medical_clinic, public;


-- 1. SELECT: пацієнти, для яких вказано електронну пошту
SELECT
    patient_id,
    first_name,
    last_name,
    phone,
    email
FROM patients
WHERE email IS NOT NULL
ORDER BY patient_id;


-- 2. SELECT + JOIN: майбутні заплановані прийоми з даними пацієнтів і лікарів
SELECT
    a.appointment_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialization,
    a.starts_at,
    a.ends_at,
    a.status
FROM appointments AS a
JOIN patients AS p
    ON p.patient_id = a.patient_id
JOIN doctors AS d
    ON d.doctor_id = a.doctor_id
WHERE a.status = 'scheduled'
  AND a.starts_at >= CURRENT_TIMESTAMP
ORDER BY a.starts_at;


-- 3. SELECT + JOIN: рецепти та призначені медикаменти
SELECT
    pr.prescription_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    pr.created_at,
    m.name AS medication_name,
    pi.dosage,
    pi.frequency,
    pi.duration_days
FROM prescriptions AS pr
JOIN appointments AS a
    ON a.appointment_id = pr.appointment_id
JOIN patients AS p
    ON p.patient_id = a.patient_id
JOIN prescription_items AS pi
    ON pi.prescription_id = pr.prescription_id
JOIN medications AS m
    ON m.medication_id = pi.medication_id
ORDER BY pr.prescription_id, pi.prescription_item_id;


-- 4. INSERT, UPDATE та DELETE виконуються в одній транзакції.
-- Наприкінці ROLLBACK скасовує всі тестові зміни й залишає початкові дані без змін.
BEGIN;

-- 4.1. INSERT: додавання тимчасового тестового пацієнта
INSERT INTO patients
    (first_name, last_name, date_of_birth, phone, email)
VALUES
    (
        'Тестовий',
        'OLTP',
        DATE '1998-04-12',
        '+380679999001',
        'lab3.oltp.patient@example.com'
    )
RETURNING
    patient_id,
    first_name,
    last_name,
    date_of_birth,
    phone,
    email;

-- Перевірка доданого запису
SELECT
    patient_id,
    first_name,
    last_name,
    phone,
    email
FROM patients
WHERE email = 'lab3.oltp.patient@example.com';


-- 4.2. UPDATE: зміна контактних даних тестового пацієнта
UPDATE patients
SET
    phone = '+380679999002',
    email = 'lab3.oltp.updated@example.com'
WHERE email = 'lab3.oltp.patient@example.com'
  AND last_name = 'OLTP'
RETURNING
    patient_id,
    first_name,
    last_name,
    phone,
    email;

-- Перевірка оновленого запису
SELECT
    patient_id,
    first_name,
    last_name,
    phone,
    email
FROM patients
WHERE email = 'lab3.oltp.updated@example.com';


-- 4.3. DELETE: видалення тестового пацієнта за конкретними умовами
DELETE FROM patients
WHERE email = 'lab3.oltp.updated@example.com'
  AND last_name = 'OLTP'
RETURNING
    patient_id,
    first_name,
    last_name,
    phone,
    email;

-- Перевірка: у межах транзакції видаленого тестового запису вже немає
SELECT
    patient_id,
    first_name,
    last_name,
    phone,
    email
FROM patients
WHERE email IN (
    'lab3.oltp.patient@example.com',
    'lab3.oltp.updated@example.com'
)
   OR last_name = 'OLTP';


-- 5. ROLLBACK: скасування INSERT, UPDATE та DELETE
ROLLBACK;

-- Підсумкова перевірка: після ROLLBACK тестового пацієнта в таблиці немає
SELECT
    patient_id,
    first_name,
    last_name,
    phone,
    email
FROM medical_clinic.patients
WHERE email IN (
    'lab3.oltp.patient@example.com',
    'lab3.oltp.updated@example.com'
)
   OR last_name = 'OLTP';
