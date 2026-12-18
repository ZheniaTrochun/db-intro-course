-- Лабораторна робота №5: рефакторинг довідника статусів прийомів.
-- Запускати на ВЖЕ ІСНУЮЧІЙ схемі medical_clinic після лабораторних №1–4.
-- Скрипт зберігає всі наявні записи та додає довідник статусів.
-- Виконувати лише один раз. Повторне виконання не потрібне.

BEGIN;

SET LOCAL search_path TO medical_clinic, public;

-- 1. Створюємо довідник статусів. Код статусу залишається стабільним ключем,
-- а зрозуміла назва, опис і ознака завершеності зберігаються в одному місці.
CREATE TABLE appointment_statuses (
    status_code VARCHAR(20) PRIMARY KEY,
    display_name VARCHAR(50) NOT NULL UNIQUE
        CHECK (btrim(display_name) <> ''),
    description TEXT NOT NULL
        CHECK (btrim(description) <> ''),
    is_final BOOLEAN NOT NULL
);

INSERT INTO appointment_statuses
    (status_code, display_name, description, is_final)
VALUES
    ('scheduled', 'Запланований', 'Прийом заплановано, він ще не завершений.', FALSE),
    ('completed', 'Завершений', 'Прийом відбувся та має збережений результат.', TRUE),
    ('cancelled', 'Скасований', 'Прийом було скасовано.', TRUE),
    ('no_show', 'Неявка', 'Пацієнт не з’явився на запланований прийом.', TRUE);

-- 2. Замінюємо перелік допустимих статусів у CHECK на зовнішній ключ.
-- У початковій схемі PostgreSQL автоматично називає inline CHECK
-- обмеження appointments_status_check.
ALTER TABLE appointments
    DROP CONSTRAINT appointments_status_check;

ALTER TABLE appointments
    ADD CONSTRAINT fk_appointments_status
        FOREIGN KEY (status)
        REFERENCES appointment_statuses (status_code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT;

COMMIT;

-- Контроль після міграції: має бути 4 статуси та 6 прийомів.
SELECT status_code, display_name, is_final
FROM medical_clinic.appointment_statuses
ORDER BY status_code;

SELECT COUNT(*) AS appointments_after_migration
FROM medical_clinic.appointments;
