-- Нормалізована схема бази даних (3НФ)
-- Лабораторна робота №5: Нормалізація бази даних
-- Виконав: Грищенко Ілля Євгенович, група ІМ-54

DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS deal_products CASCADE;
DROP TABLE IF EXISTS deals CASCADE;
DROP TABLE IF EXISTS deal_statuses CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS users CASCADE;

DROP TYPE IF EXISTS task_status CASCADE;
DROP TYPE IF EXISTS task_type CASCADE;
DROP TYPE IF EXISTS deal_status CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;

-- 1. Користувацькі типи (ENUM)
CREATE TYPE user_role AS ENUM ('admin', 'manager');
CREATE TYPE task_type AS ENUM ('call', 'meeting', 'email');
CREATE TYPE task_status AS ENUM ('pending', 'completed');

-- 2. Співробітники системи
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'manager',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_email CHECK (email LIKE '%@%.%')
);

-- 3. Клієнти (1НФ: contact_person розділено на атомарні first_name та last_name)
CREATE TABLE clients (
    id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_clients_email CHECK (email LIKE '%@%.%')
);

-- 4. Довідник товарів та послуг (3НФ)
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    base_price DECIMAL(12, 2) NOT NULL CHECK (base_price >= 0)
);

-- 5. Довідник статусів угод (3НФ)
CREATE TABLE deal_statuses (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- 6. Угоди (2НФ: без обчислюваного total_amount; 3НФ: зовнішній ключ status_id)
CREATE TABLE deals (
    id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    manager_id INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    status_id INT NOT NULL REFERENCES deal_statuses(id) ON DELETE RESTRICT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_deals_client_id ON deals(client_id);
CREATE INDEX idx_deals_manager_id ON deals(manager_id);
CREATE INDEX idx_deals_status_id ON deals(status_id);

-- 7. Позиції товарів в угоді (2НФ: M:N)
CREATE TABLE deal_products (
    id SERIAL PRIMARY KEY,
    deal_id INT NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    actual_price DECIMAL(12, 2) NOT NULL CHECK (actual_price >= 0),
    CONSTRAINT uq_deal_product UNIQUE (deal_id, product_id)
);

-- 8. Завдання менеджерів
CREATE TABLE tasks (
    id SERIAL PRIMARY KEY,
    deal_id INT REFERENCES deals(id) ON DELETE SET NULL,
    assigned_to INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    task_type task_type NOT NULL,
    due_date TIMESTAMP WITH TIME ZONE NOT NULL,
    status task_status NOT NULL DEFAULT 'pending'
);

-- 9. Журнал аудиту
CREATE TABLE audit_logs (
    id SERIAL PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INT NOT NULL,
    changed_by INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    action VARCHAR(50) NOT NULL,
    old_data JSONB,
    new_data JSONB,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Тестові дані (узгоджені з Лабораторною роботою №2)
INSERT INTO users (full_name, email, password_hash, role, created_at) VALUES
    ('Рубан Олексій', 'oleksii.ruban@company.ua', '$2b$12$e8YQ5FvX1xK8dJ.0qP9h6u3fE7aK5bL8cM9n0oP1qR2sT3uV4wX5y', 'admin', '2026-09-01 09:00:00+03'),
    ('Віталій Гладченко', 'vitalii.hladchenko@company.ua', '$2b$12$K1rT5mY8zP3wQ6vX9sA2b.4cD7eF0gH3jK6mN9pQ2sU5wX8yA1b2c', 'manager', '2026-09-05 10:15:00+03'),
    ('Симоненко Поліна', 'polina.symonenko@company.ua', '$2b$12$L2sU6nZ9aQ4xR7wY0tB3c.5dE8fG1hI4kL7nO0qR3tV6xY9zB2c3d', 'manager', '2026-09-10 11:30:00+03'),
    ('Грищенко Ілля', 'illia.hryshchenko@company.ua', '$2b$12$M3tV7oA0bR5yS8xZ1uC4d.6eF9gH2iJ5lM8oP1rS4uW7yZ0aC3d4e', 'manager', '2026-09-12 14:00:00+03'),
    ('Андрій Ковальчук', 'andrii.kovalchuk@company.ua', '$2b$12$N4uW8pB1cS6zT9yA2vD5e.7fG0hI3jK6mN9pQ2sT5vX8zA1bD4e5f', 'manager', '2026-09-15 09:45:00+03');

INSERT INTO clients (company_name, first_name, last_name, phone, email, created_at) VALUES
    ('ТОВ «Нова Пошта Технолоджі»', 'Тарас', 'Мельник', '+380501112233', 'tech@novaposhta.ua', '2026-09-16 10:00:00+03'),
    ('ПрАТ «Київстар Дігітал»', 'Олена', 'Шевченко', '+380672223344', 'digital@kyivstar.net', '2026-09-18 11:20:00+03'),
    ('ТОВ «Розетка Маркетплейс»', 'Богдан', 'Коваленко', '+380633334455', 'b2b@rozetka.ua', '2026-09-20 15:40:00+03'),
    ('ПП «Агро-Експорт Груп»', 'Ірина', 'Бондаренко', '+380444445566', 'sales@agroexport.com.ua', '2026-09-25 09:10:00+03'),
    ('ТОВ «Фармак Інновації»', 'Максим', 'Кравченко', '+380505556677', 'partners@farmak.ua', '2026-10-01 13:00:00+03');

INSERT INTO products (name, base_price) VALUES
    ('Впровадження CRM-системи (базовий пакет)', 25000.00),
    ('Інтеграція з IP-телефонією та месенджерами', 12000.00),
    ('Річна підписка на хмарну інфраструктуру', 18000.00),
    ('Розробка індивідуального модуля аналітики', 35000.00),
    ('Пакет технічної підтримки 24/7 (1 місяць)', 8000.00),
    ('Корпоративний тренінг для персоналу', 10000.00);

INSERT INTO deal_statuses (name) VALUES
    ('new'),
    ('negotiation'),
    ('contract'),
    ('won'),
    ('lost');

INSERT INTO deals (client_id, manager_id, status_id, created_at, updated_at) VALUES
    (1, 1, 4, '2026-09-18 12:00:00+03', '2026-10-05 16:30:00+03'),
    (2, 2, 3, '2026-09-22 14:15:00+03', '2026-10-12 11:00:00+03'),
    (3, 3, 2, '2026-09-28 09:30:00+03', '2026-10-15 17:20:00+03'),
    (4, 4, 1, '2026-10-05 15:00:00+03', '2026-10-05 15:00:00+03'),
    (5, 2, 5, '2026-10-08 10:45:00+03', '2026-10-20 18:00:00+03');

INSERT INTO deal_products (deal_id, product_id, quantity, actual_price) VALUES
    (1, 1, 1, 25000.00),
    (1, 2, 1, 12000.00),
    (1, 3, 1, 18000.00),
    (2, 1, 1, 24000.00),
    (2, 4, 1, 35000.00),
    (2, 2, 1, 12000.00),
    (3, 1, 1, 25000.00),
    (3, 3, 1, 18000.00),
    (4, 1, 1, 25000.00),
    (4, 6, 1, 10000.00),
    (5, 1, 1, 25000.00);

INSERT INTO tasks (deal_id, assigned_to, task_type, due_date, status) VALUES
    (3, 3, 'call', CURRENT_TIMESTAMP + INTERVAL '1 day', 'pending'),
    (2, 2, 'meeting', CURRENT_TIMESTAMP + INTERVAL '2 days', 'pending'),
    (1, 1, 'email', CURRENT_TIMESTAMP - INTERVAL '3 days', 'completed'),
    (4, 4, 'call', CURRENT_TIMESTAMP + INTERVAL '4 hours', 'pending'),
    (5, 2, 'email', CURRENT_TIMESTAMP - INTERVAL '5 days', 'completed'),
    (NULL, 1, 'meeting', CURRENT_TIMESTAMP + INTERVAL '3 days', 'pending');

INSERT INTO audit_logs (entity_type, entity_id, changed_by, action, old_data, new_data, created_at) VALUES
    ('deal', 1, 1, 'CREATE', NULL, '{"client_id": 1, "manager_id": 1, "status": "new"}'::jsonb, '2026-09-18 12:00:00+03'),
    ('deal', 1, 1, 'UPDATE_STATUS', '{"status": "contract"}'::jsonb, '{"status": "won"}'::jsonb, '2026-10-05 16:30:00+03'),
    ('task', 3, 1, 'UPDATE_STATUS', '{"status": "pending"}'::jsonb, '{"status": "completed"}'::jsonb, '2026-10-06 11:00:00+03'),
    ('client', 2, 2, 'UPDATE_DATA', '{"first_name": "Олена"}'::jsonb, '{"first_name": "Олена", "last_name": "Шевченко"}'::jsonb, '2026-10-08 14:10:00+03'),
    ('deal', 5, 2, 'UPDATE_STATUS', '{"status": "negotiation"}'::jsonb, '{"status": "lost", "reason": "перевищення бюджету клієнта"}'::jsonb, '2026-10-20 18:00:00+03');

-- Перевірка розрахунку суми угод без дублювання total_amount
SELECT 
    d.id AS deal_id,
    c.company_name,
    ds.name AS status,
    SUM(dp.quantity * dp.actual_price) AS calculated_total
FROM deals d
JOIN clients c ON d.client_id = c.id
JOIN deal_statuses ds ON d.status_id = ds.id
JOIN deal_products dp ON d.id = dp.deal_id
GROUP BY d.id, c.company_name, ds.name
ORDER BY d.id;