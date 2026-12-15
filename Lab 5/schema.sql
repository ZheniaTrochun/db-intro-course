-- Нормалізована схема бази даних OpenCRM (3NF, DDL)
-- Лабораторна робота №5: Нормалізація бази даних
-- Виконав: Гладченко Віталій (група ІМ-54)

-- Очищення існуючих об'єктів для ідемпотентності
DROP VIEW IF EXISTS v_deals_summary;
DROP TABLE IF EXISTS audit_log_changes CASCADE;
DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS deal_products CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS deals CASCADE;
DROP TABLE IF EXISTS client_contacts CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS users CASCADE;

DROP TYPE IF EXISTS task_status CASCADE;
DROP TYPE IF EXISTS task_type CASCADE;
DROP TYPE IF EXISTS deal_status CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;

-- 1. Користувацькі перелічувані типи (ENUM)
CREATE TYPE user_role AS ENUM ('admin', 'manager');
CREATE TYPE deal_status AS ENUM ('new', 'negotiation', 'contract', 'won', 'lost');
CREATE TYPE task_type AS ENUM ('call', 'meeting', 'email');
CREATE TYPE task_status AS ENUM ('pending', 'completed');

-- 2. Співробітники (користувачі системи) — 3NF
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'manager',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_email CHECK (email LIKE '%@%.%')
);

COMMENT ON TABLE users IS 'Співробітники та менеджери системи OpenCRM';

-- 3. Компанії-клієнти (нормалізовано: відокремлено від контактних осіб) — 3NF
CREATE TABLE clients (
    id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE clients IS 'Компанії-контрагенти (клієнтська база)';

-- 4. Контактні особи клієнтів (нова таблиця, усуває 1NF/3NF аномалії в clients) — 3NF
CREATE TABLE client_contacts (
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

CREATE INDEX idx_client_contacts_client_id ON client_contacts(client_id);

COMMENT ON TABLE client_contacts IS 'Контактні особи компаній-клієнтів';

-- 5. Довідник товарів та послуг — 3NF
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    base_price DECIMAL(12, 2) NOT NULL CHECK (base_price >= 0)
);

COMMENT ON TABLE products IS 'Каталог товарів та сервісних послуг';

-- 6. Угоди воронки продажів (нормалізовано: видалено похідний стовпець total_amount) — 3NF
CREATE TABLE deals (
    id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    manager_id INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    status deal_status NOT NULL DEFAULT 'new',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_deals_client_id ON deals(client_id);
CREATE INDEX idx_deals_manager_id ON deals(manager_id);
CREATE INDEX idx_deals_status ON deals(status);

COMMENT ON TABLE deals IS 'Угоди воронки продажів (сума обчислюється з deal_products)';

-- 7. Позиції товарів в угоді (асоціативна таблиця M:N) — 3NF
CREATE TABLE deal_products (
    id SERIAL PRIMARY KEY,
    deal_id INT NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    actual_price DECIMAL(12, 2) NOT NULL CHECK (actual_price >= 0),
    CONSTRAINT uq_deal_product UNIQUE (deal_id, product_id)
);

CREATE INDEX idx_deal_products_deal_id ON deal_products(deal_id);
CREATE INDEX idx_deal_products_product_id ON deal_products(product_id);

COMMENT ON TABLE deal_products IS 'Позиції товарів, включених до конкретної угоди';

-- 8. Завдання та активності менеджерів — 3NF
CREATE TABLE tasks (
    id SERIAL PRIMARY KEY,
    deal_id INT REFERENCES deals(id) ON DELETE SET NULL,
    assigned_to INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    task_type task_type NOT NULL,
    due_date TIMESTAMP WITH TIME ZONE NOT NULL,
    status task_status NOT NULL DEFAULT 'pending'
);

CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_deal_id ON tasks(deal_id);
CREATE INDEX idx_tasks_due_date ON tasks(due_date);

COMMENT ON TABLE tasks IS 'Оперативні завдання (дзвінки, зустрічі, листи) менеджерів';

-- 9. Заголовки подій журналу аудиту (нормалізовано: без JSONB) — 3NF
CREATE TABLE audit_logs (
    id SERIAL PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INT NOT NULL,
    changed_by INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    action VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_changed_by ON audit_logs(changed_by);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

COMMENT ON TABLE audit_logs IS 'Заголовки подій журналу аудиту змін сутностей системи';

-- 10. Деталізація змін по полях (нова таблиця, усуває порушення 1NF через JSONB) — 3NF
CREATE TABLE audit_log_changes (
    id SERIAL PRIMARY KEY,
    audit_log_id INT NOT NULL REFERENCES audit_logs(id) ON DELETE CASCADE,
    field_name VARCHAR(100) NOT NULL,
    old_value TEXT,
    new_value TEXT,
    CONSTRAINT uq_audit_log_field UNIQUE (audit_log_id, field_name)
);

CREATE INDEX idx_audit_log_changes_log_id ON audit_log_changes(audit_log_id);

COMMENT ON TABLE audit_log_changes IS 'Атомарні зміни значень окремих полів у межах події аудиту';

-- 11. Представлення для отримання угод із розрахованою сумою (без дублювання даних)
CREATE VIEW v_deals_summary AS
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
