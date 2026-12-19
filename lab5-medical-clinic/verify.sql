-- Перевірка фінальної схеми medical_clinic після міграції або повного створення.
SET search_path TO medical_clinic, public;

-- 1. Кількість записів у кожній таблиці.
SELECT 'patients' AS table_name, COUNT(*) AS row_count FROM patients
UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL SELECT 'medications', COUNT(*) FROM medications
UNION ALL SELECT 'appointment_statuses', COUNT(*) FROM appointment_statuses
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'prescriptions', COUNT(*) FROM prescriptions
UNION ALL SELECT 'prescription_items', COUNT(*) FROM prescription_items
ORDER BY table_name;

-- 2. Прийоми з назвами статусів із довідника.
SELECT
    a.appointment_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    d.first_name || ' ' || d.last_name AS doctor_name,
    a.status AS status_code,
    s.display_name AS status_name,
    s.is_final,
    a.starts_at
FROM appointments AS a
JOIN patients AS p ON p.patient_id = a.patient_id
JOIN doctors AS d ON d.doctor_id = a.doctor_id
JOIN appointment_statuses AS s ON s.status_code = a.status
ORDER BY a.starts_at;

-- 3. Підрахунок прийомів за статусом.
SELECT
    s.status_code,
    s.display_name,
    COUNT(a.appointment_id) AS appointments_count
FROM appointment_statuses AS s
LEFT JOIN appointments AS a ON a.status = s.status_code
GROUP BY s.status_code, s.display_name
ORDER BY s.status_code;

-- 4. Рецепти та медикаменти: перевірка, що інші зв'язки залишилися працездатними.
SELECT
    pr.prescription_id,
    pr.appointment_id,
    m.name AS medication_name,
    pi.dosage,
    pi.frequency,
    pi.duration_days
FROM prescriptions AS pr
JOIN prescription_items AS pi ON pi.prescription_id = pr.prescription_id
JOIN medications AS m ON m.medication_id = pi.medication_id
ORDER BY pr.prescription_id, pi.prescription_item_id;

-- 5. Перевірка відсутності прийомів із невідомим статусом: очікується 0.
SELECT COUNT(*) AS appointments_without_status
FROM appointments AS a
LEFT JOIN appointment_statuses AS s ON s.status_code = a.status
WHERE s.status_code IS NULL;

-- 6. Перевірка наявності основного FK-обмеження.
SELECT
    conname AS constraint_name,
    pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conrelid = 'medical_clinic.appointments'::regclass
  AND conname = 'fk_appointments_status';
