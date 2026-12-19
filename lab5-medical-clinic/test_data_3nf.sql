-- Тестові дані для фінальної схеми medical_clinic з довідником статусів.
-- Запускати після schema_3nf.sql у чистій схемі.
-- Якщо застосовано migrate_to_3nf.sql до наявної бази, цей файл не потрібний.

BEGIN;
SET LOCAL search_path TO medical_clinic, public;

TRUNCATE TABLE
    prescription_items,
    prescriptions,
    appointments,
    medications,
    patients,
    doctors,
    appointment_statuses
RESTART IDENTITY;

INSERT INTO patients (first_name, last_name, date_of_birth, phone, email) VALUES
    ('Олена', 'Савчук', '1999-05-14', '+380671110001', 'olena.savchuk@example.com'),
    ('Максим', 'Коваль', '1987-09-22', '+380671110002', 'maksym.koval@example.com'),
    ('Ірина', 'Мельник', '2001-02-11', '+380671110003', 'iryna.melnyk@example.com'),
    ('Андрій', 'Бондар', '1975-11-08', '+380671110004', 'andrii.bondar@example.com'),
    ('Марія', 'Шевченко', '1993-07-30', '+380671110005', NULL);

INSERT INTO doctors (first_name, last_name, specialization, phone, email) VALUES
    ('Сергій', 'Петренко', 'Терапевт', '+380672220001', 'petrenko@example.com'),
    ('Наталія', 'Кравченко', 'Кардіолог', '+380672220002', 'kravchenko@example.com'),
    ('Олександр', 'Ткаченко', 'Невролог', '+380672220003', 'tkachenko@example.com'),
    ('Ірина', 'Мороз', 'Дерматолог', '+380672220004', 'moroz@example.com'),
    ('Віктор', 'Лисенко', 'Офтальмолог', '+380672220005', NULL);

INSERT INTO medications (name, active_ingredient, dosage_form, strength) VALUES
    ('Тестовий засіб А', 'Умовна речовина А', 'таблетки', '250 мг (умовно)'),
    ('Тестовий засіб Б', 'Умовна речовина Б', 'капсули', '100 мг (умовно)'),
    ('Тестовий засіб В', 'Умовна речовина В', 'розчин', '5% (умовно)'),
    ('Тестовий засіб Г', 'Умовна речовина Г', 'мазь', '10 г (умовно)'),
    ('Тестовий засіб Д', 'Умовна речовина Д', 'краплі', '20 мл (умовно)');

INSERT INTO appointment_statuses (status_code, display_name, description, is_final) VALUES
    ('scheduled', 'Запланований', 'Прийом заплановано, він ще не завершений.', FALSE),
    ('completed', 'Завершений', 'Прийом відбувся та має збережений результат.', TRUE),
    ('cancelled', 'Скасований', 'Прийом було скасовано.', TRUE),
    ('no_show', 'Неявка', 'Пацієнт не з’явився на запланований прийом.', TRUE);

INSERT INTO appointments
    (patient_id, doctor_id, starts_at, ends_at, reason, status, result)
VALUES
    (1, 1,
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '30 days') + INTERVAL '9 hours',
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '30 days') + INTERVAL '9 hours 30 minutes',
     'Планова консультація', 'completed', 'Консультацію завершено. Демонстраційний результат.'),
    (2, 2,
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '20 days') + INTERVAL '10 hours',
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '20 days') + INTERVAL '10 hours 30 minutes',
     'Повторна консультація', 'completed', 'Прийом завершено. Інформацію збережено.'),
    (3, 3,
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '15 days') + INTERVAL '11 hours',
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '15 days') + INTERVAL '11 hours 30 minutes',
     'Первинна консультація', 'completed', 'Консультацію завершено.'),
    (4, 1,
     date_trunc('day', CURRENT_TIMESTAMP + INTERVAL '2 days') + INTERVAL '9 hours',
     date_trunc('day', CURRENT_TIMESTAMP + INTERVAL '2 days') + INTERVAL '9 hours 30 minutes',
     'Плановий огляд', 'scheduled', NULL),
    (5, 4,
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '10 days') + INTERVAL '12 hours',
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '10 days') + INTERVAL '12 hours 30 minutes',
     'Запис на консультацію', 'cancelled', NULL),
    (1, 5,
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '8 days') + INTERVAL '13 hours',
     date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '8 days') + INTERVAL '13 hours 30 minutes',
     'Повторний огляд', 'no_show', NULL);

INSERT INTO prescriptions (appointment_id, created_at, notes) VALUES
    (1, date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '30 days') + INTERVAL '9 hours 40 minutes', 'Демонстраційний рецепт №1.'),
    (2, date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '20 days') + INTERVAL '10 hours 40 minutes', 'Демонстраційний рецепт №2.'),
    (3, date_trunc('day', CURRENT_TIMESTAMP - INTERVAL '15 days') + INTERVAL '11 hours 40 minutes', 'Демонстраційний рецепт №3.');

INSERT INTO prescription_items
    (prescription_id, medication_id, dosage, frequency, duration_days, instructions)
VALUES
    (1, 1, '1 умовна одиниця', '2 рази на день (тест)', 5, 'Демонстраційний запис, не для лікування.'),
    (1, 2, '1 умовна одиниця', '1 раз на день (тест)', 7, 'Демонстраційний запис, не для лікування.'),
    (2, 2, '2 умовні одиниці', '1 раз на день (тест)', 5, 'Демонстраційний запис, не для лікування.'),
    (2, 3, '1 умовна одиниця', 'За тестовим розкладом', 3, 'Демонстраційний запис, не для лікування.'),
    (3, 4, '1 умовна одиниця', 'За тестовим розкладом', 4, 'Демонстраційний запис, не для лікування.'),
    (3, 5, '1 умовна одиниця', '1 раз на день (тест)', 6, 'Демонстраційний запис, не для лікування.');

COMMIT;

SELECT 'patients' AS table_name, COUNT(*) AS row_count FROM medical_clinic.patients
UNION ALL SELECT 'doctors', COUNT(*) FROM medical_clinic.doctors
UNION ALL SELECT 'medications', COUNT(*) FROM medical_clinic.medications
UNION ALL SELECT 'appointment_statuses', COUNT(*) FROM medical_clinic.appointment_statuses
UNION ALL SELECT 'appointments', COUNT(*) FROM medical_clinic.appointments
UNION ALL SELECT 'prescriptions', COUNT(*) FROM medical_clinic.prescriptions
UNION ALL SELECT 'prescription_items', COUNT(*) FROM medical_clinic.prescription_items
ORDER BY table_name;
