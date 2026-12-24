-- Міграційний скрипт ALTER TABLE для переведення схеми Lab 2 у 3NF
-- Лабораторна робота №5: Нормалізація бази даних

BEGIN;

-- 1. Нормалізація таблиці clients -> clients + client_contacts
CREATE TABLE IF NOT EXISTS client_contacts (
    id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    full_name VARCHAR(255) NOT NULL,
    position VARCHAR(150),
    phone VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_client_contacts_email CHECK (email LIKE '%@%.%'),
    CONSTRAINT uq_client_contact_email UNIQUE (client_id, email)
);

INSERT INTO client_contacts (client_id, full_name, phone, email, is_primary, created_at)
SELECT id, contact_person, phone, email, TRUE, created_at
FROM clients;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS chk_clients_email,
    DROP COLUMN IF EXISTS contact_person,
    DROP COLUMN IF EXISTS phone,
    DROP COLUMN IF EXISTS email,
    ADD CONSTRAINT uq_clients_company_name UNIQUE (company_name);

-- 2. Нормалізація таблиці deals (усунення надлишкового похідного стовпця total_amount)
ALTER TABLE deals
    DROP COLUMN IF EXISTS total_amount;

CREATE OR REPLACE VIEW v_deals_summary AS
SELECT
    d.id,
    d.client_id,
    d.manager_id,
    d.status,
    COALESCE(SUM(dp.quantity * dp.actual_price), 0.00) AS total_amount,
    d.created_at,
    d.updated_at
FROM deals d
LEFT JOIN deal_products dp ON d.id = dp.deal_id
GROUP BY d.id, d.client_id, d.manager_id, d.status, d.created_at, d.updated_at;

-- 3. Нормалізація таблиці audit_logs -> audit_logs + audit_log_changes (усунення неатомарних JSONB)
CREATE TABLE IF NOT EXISTS audit_log_changes (
    id SERIAL PRIMARY KEY,
    audit_log_id INT NOT NULL REFERENCES audit_logs(id) ON DELETE CASCADE,
    field_name VARCHAR(100) NOT NULL,
    old_value TEXT,
    new_value TEXT,
    CONSTRAINT uq_audit_log_field UNIQUE (audit_log_id, field_name)
);

INSERT INTO audit_log_changes (audit_log_id, field_name, old_value, new_value)
SELECT
    a.id,
    k.key AS field_name,
    a.old_data ->> k.key AS old_value,
    a.new_data ->> k.key AS new_value
FROM audit_logs a
CROSS JOIN LATERAL (
    SELECT jsonb_object_keys(COALESCE(a.old_data, '{}'::jsonb) || COALESCE(a.new_data, '{}'::jsonb)) AS key
) k;

ALTER TABLE audit_logs
    DROP COLUMN IF EXISTS old_data,
    DROP COLUMN IF EXISTS new_data;

COMMIT;
