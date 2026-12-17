-- Лабораторна робота №4
-- Аналітичні SQL-запити (OLAP) для системи обліку амбулаторних прийомів
-- Використовується схема medical_clinic з лабораторних робіт №1–3.
-- Скрипт містить лише SELECT-запити та не змінює дані.

SET search_path TO medical_clinic, public;

-- =====================================================================
-- A. Базова агрегація
-- =====================================================================

-- Q1. Загальна статистика амбулаторних прийомів.
SELECT
    COUNT(*) AS total_appointments,
    COUNT(*) FILTER (WHERE status = 'completed') AS completed_appointments,
    COUNT(*) FILTER (WHERE status = 'scheduled') AS scheduled_appointments,
    MIN(starts_at) AS first_appointment,
    MAX(starts_at) AS last_appointment
FROM appointments;

-- Q2. Середня, мінімальна та максимальна тривалість прийому в хвилинах.
SELECT
    ROUND(AVG(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 60), 2) AS avg_duration_minutes,
    MIN(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 60) AS min_duration_minutes,
    MAX(EXTRACT(EPOCH FROM (ends_at - starts_at)) / 60) AS max_duration_minutes
FROM appointments;

-- =====================================================================
-- B. Групування та фільтрування груп
-- =====================================================================

-- Q3. Кількість прийомів за кожним статусом.
SELECT
    status,
    COUNT(*) AS appointments_count
FROM appointments
GROUP BY status
ORDER BY appointments_count DESC, status;

-- Q4. Кількість прийомів і середня тривалість за спеціалізаціями лікарів.
SELECT
    d.specialization,
    COUNT(a.appointment_id) AS appointments_count,
    ROUND(AVG(EXTRACT(EPOCH FROM (a.ends_at - a.starts_at)) / 60), 2) AS avg_duration_minutes
FROM doctors AS d
LEFT JOIN appointments AS a
    ON a.doctor_id = d.doctor_id
GROUP BY d.specialization
ORDER BY appointments_count DESC, d.specialization;

-- Q5. Лікарі, які провели більше одного прийому.
SELECT
    d.doctor_id,
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialization,
    COUNT(a.appointment_id) AS appointments_count
FROM doctors AS d
JOIN appointments AS a
    ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization
HAVING COUNT(a.appointment_id) > 1
ORDER BY appointments_count DESC;

-- =====================================================================
-- C. Запити з JOIN
-- =====================================================================

-- Q6. INNER JOIN: список прийомів із даними пацієнтів і лікарів.
SELECT
    a.appointment_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialization,
    a.starts_at,
    a.status
FROM appointments AS a
INNER JOIN patients AS p
    ON p.patient_id = a.patient_id
INNER JOIN doctors AS d
    ON d.doctor_id = a.doctor_id
ORDER BY a.starts_at;

-- Q7. LEFT JOIN: усі пацієнти та кількість їхніх прийомів,
-- включно з пацієнтами, які ще не мають записів.
SELECT
    p.patient_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    COUNT(a.appointment_id) AS appointments_count
FROM patients AS p
LEFT JOIN appointments AS a
    ON a.patient_id = p.patient_id
GROUP BY p.patient_id, p.first_name, p.last_name
ORDER BY appointments_count DESC, p.patient_id;

-- Q8. RIGHT JOIN: усі медикаменти та кількість їх призначень.
-- Медикаменти, які ще не використовувалися в рецептах, також залишаються у вибірці.
SELECT
    m.medication_id,
    m.name AS medication_name,
    COUNT(pi.prescription_item_id) AS prescriptions_count
FROM prescription_items AS pi
RIGHT JOIN medications AS m
    ON m.medication_id = pi.medication_id
GROUP BY m.medication_id, m.name
ORDER BY prescriptions_count DESC, m.name;

-- Q9. FULL JOIN: порівняння кількості прийомів і рецептів для кожного пацієнта.
-- Обидві частини агрегуються окремо, щоб не множити рядки під час об'єднання.
SELECT
    COALESCE(visit_stats.patient_id, prescription_stats.patient_id) AS patient_id,
    COALESCE(visit_stats.appointments_count, 0) AS appointments_count,
    COALESCE(prescription_stats.prescriptions_count, 0) AS prescriptions_count
FROM (
    SELECT patient_id, COUNT(*) AS appointments_count
    FROM appointments
    GROUP BY patient_id
) AS visit_stats
FULL JOIN (
    SELECT a.patient_id, COUNT(pr.prescription_id) AS prescriptions_count
    FROM appointments AS a
    INNER JOIN prescriptions AS pr
        ON pr.appointment_id = a.appointment_id
    GROUP BY a.patient_id
) AS prescription_stats
    ON prescription_stats.patient_id = visit_stats.patient_id
ORDER BY patient_id;

-- Q10. CROSS JOIN: матриця «лікар × статус прийому» з кількістю прийомів.
SELECT
    d.doctor_id,
    d.first_name || ' ' || d.last_name AS doctor_name,
    statuses.status,
    COUNT(a.appointment_id) AS appointments_count
FROM doctors AS d
CROSS JOIN (
    SELECT DISTINCT status
    FROM appointments
) AS statuses
LEFT JOIN appointments AS a
    ON a.doctor_id = d.doctor_id
   AND a.status = statuses.status
GROUP BY d.doctor_id, d.first_name, d.last_name, statuses.status
ORDER BY doctor_name, statuses.status;

-- =====================================================================
-- D. Багатотаблична агрегація
-- =====================================================================

-- Q11. Кількість прийомів, рецептів і тривалість призначень за спеціалізаціями.
SELECT
    d.specialization,
    COUNT(DISTINCT a.appointment_id) AS appointments_count,
    COUNT(DISTINCT pr.prescription_id) AS prescriptions_count,
    COALESCE(SUM(pi.duration_days), 0) AS total_prescribed_days
FROM doctors AS d
LEFT JOIN appointments AS a
    ON a.doctor_id = d.doctor_id
LEFT JOIN prescriptions AS pr
    ON pr.appointment_id = a.appointment_id
LEFT JOIN prescription_items AS pi
    ON pi.prescription_id = pr.prescription_id
GROUP BY d.specialization
ORDER BY appointments_count DESC, d.specialization;

-- Q12. Частота використання медикаментів і середня тривалість призначень.
SELECT
    m.name AS medication_name,
    COUNT(pi.prescription_item_id) AS usage_count,
    ROUND(AVG(pi.duration_days), 2) AS avg_duration_days,
    MIN(pi.duration_days) AS min_duration_days,
    MAX(pi.duration_days) AS max_duration_days
FROM medications AS m
LEFT JOIN prescription_items AS pi
    ON pi.medication_id = m.medication_id
GROUP BY m.medication_id, m.name
ORDER BY usage_count DESC, m.name;

-- =====================================================================
-- E. Підзапити
-- =====================================================================

-- Q13. Підзапит у WHERE: медикаменти, кількість призначень яких
-- перевищує середню кількість використань одного медикаменту.
SELECT
    m.medication_id,
    m.name AS medication_name,
    (
        SELECT COUNT(*)
        FROM prescription_items AS pi
        WHERE pi.medication_id = m.medication_id
    ) AS usage_count
FROM medications AS m
WHERE (
    SELECT COUNT(*)
    FROM prescription_items AS pi
    WHERE pi.medication_id = m.medication_id
) > (
    SELECT AVG(medication_usage.usage_count)
    FROM (
        SELECT COUNT(pi2.prescription_item_id) AS usage_count
        FROM medications AS m2
        LEFT JOIN prescription_items AS pi2
            ON pi2.medication_id = m2.medication_id
        GROUP BY m2.medication_id
    ) AS medication_usage
)
ORDER BY usage_count DESC;

-- Q14. Підзапити у SELECT: для кожного пацієнта показати кількість прийомів
-- та дату його останнього прийому.
SELECT
    p.patient_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    (
        SELECT COUNT(*)
        FROM appointments AS a
        WHERE a.patient_id = p.patient_id
    ) AS appointments_count,
    (
        SELECT MAX(a.starts_at)
        FROM appointments AS a
        WHERE a.patient_id = p.patient_id
    ) AS last_appointment_at
FROM patients AS p
ORDER BY patient_name;

-- Q15. Підзапит у HAVING: лікарі, кількість прийомів яких
-- перевищує середню кількість прийомів на одного лікаря.
SELECT
    d.doctor_id,
    d.first_name || ' ' || d.last_name AS doctor_name,
    COUNT(a.appointment_id) AS appointments_count
FROM doctors AS d
LEFT JOIN appointments AS a
    ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name
HAVING COUNT(a.appointment_id) > (
    SELECT AVG(doctor_appointments.appointments_count)
    FROM (
        SELECT COUNT(a2.appointment_id) AS appointments_count
        FROM doctors AS d2
        LEFT JOIN appointments AS a2
            ON a2.doctor_id = d2.doctor_id
        GROUP BY d2.doctor_id
    ) AS doctor_appointments
)
ORDER BY appointments_count DESC;

-- Q16. NOT EXISTS: пацієнти, для яких ще не створювали рецептів.
SELECT
    p.patient_id,
    p.first_name || ' ' || p.last_name AS patient_name
FROM patients AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM appointments AS a
    INNER JOIN prescriptions AS pr
        ON pr.appointment_id = a.appointment_id
    WHERE a.patient_id = p.patient_id
)
ORDER BY patient_name;
