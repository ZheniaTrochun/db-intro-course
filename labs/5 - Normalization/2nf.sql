-- Лабораторна робота №5. Крок 2: перехід від 1НФ до 2НФ (OpenCRM)
-- Виконав: Рубан Олексій (ІМ-54)

DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS deal_products CASCADE;
DROP TABLE IF EXISTS deals CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS product_categories CASCADE;
DROP TABLE IF EXISTS client_phones CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS companies CASCADE;
DROP TABLE IF EXISTS users CASCADE;

DROP TYPE IF EXISTS task_status CASCADE;
DROP TYPE IF EXISTS task_type CASCADE;
DROP TYPE IF EXISTS deal_status CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;

CREATE TYPE user_role AS ENUM ('admin', 'manager');
CREATE TYPE deal_status AS ENUM ('new', 'negotiation', 'contract', 'won', 'lost');
CREATE TYPE task_type AS ENUM ('call', 'meeting', 'email');
CREATE TYPE task_status AS ENUM ('pending', 'completed');

-- Співробітники
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'manager',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_email CHECK (email LIKE '%@%.%')
);

-- Клієнти (у 2НФ, але company_name -> company_city порушує 3НФ)
CREATE TABLE clients (
    id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    company_city VARCHAR(100) NOT NULL,
    contact_first_name VARCHAR(100) NOT NULL,
    contact_last_name VARCHAR(100) NOT NULL,
    contact_position VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_clients_email CHECK (email LIKE '%@%.%')
);

-- Телефони клієнтів
CREATE TABLE client_phones (
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    phone VARCHAR(50) NOT NULL,
    PRIMARY KEY (client_id, phone)
);

-- Каталог товарів винесено з deal_products (у 2НФ, але category_name -> category_description порушує 3НФ)
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    category_name VARCHAR(100) NOT NULL,
    category_description VARCHAR(255) NOT NULL,
    base_price DECIMAL(12, 2) NOT NULL CHECK (base_price >= 0)
);

-- Комерційні угоди
CREATE TABLE deals (
    id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    manager_id INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    status deal_status NOT NULL DEFAULT 'new',
    total_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Позиції угод (залишилися тільки атрибути, що залежать від усього ключа (deal_id, product_id))
CREATE TABLE deal_products (
    deal_id INT NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    actual_price DECIMAL(12, 2) NOT NULL CHECK (actual_price >= 0),
    PRIMARY KEY (deal_id, product_id)
);

-- Завдання менеджерів
CREATE TABLE tasks (
    id SERIAL PRIMARY KEY,
    deal_id INT REFERENCES deals(id) ON DELETE SET NULL,
    assigned_to INT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    task_type task_type NOT NULL,
    due_date TIMESTAMP WITH TIME ZONE NOT NULL,
    status task_status NOT NULL DEFAULT 'pending'
);

-- Журнал аудиту подій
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

-- Тестові дані
INSERT INTO users (first_name, last_name, email, password_hash, role, created_at) VALUES
    ('Олексій', 'Рубан', 'oleksii.ruban@opencrm.ua', '$2b$12$e8YQ5FvX1xK8dJ.0qP9h6u3fE7aK5bL8cM9n0oP1qR2sT3uV4wX5y', 'admin', '2026-09-01 09:00:00+03'),
    ('Віталій', 'Гладченко', 'vitalii.hladchenko@opencrm.ua', '$2b$12$9vM4kR7pT2wL8xQ1nF5cE.7hJ3dG6sB0yU4iO9aP2eW5rY8tK1mQ6', 'manager', '2026-09-05 10:15:00+03'),
    ('Поліна', 'Симоненко', 'polina.symonenko@opencrm.ua', '$2b$12$3xK9pW2mN7qR4vT8bL1yC.5gF0hJ6dS9aE3uI7oP4wY1rT6nM8kZ2', 'manager', '2026-09-10 11:30:00+03'),
    ('Ілля', 'Грищенко', 'illia.hryshchenko@opencrm.ua', '$2b$12$7pL2nQ8vR4xT9mK1wF6yD.2cH5jG0sB8aE4uO3iP9wY7rT1nM5kX4', 'manager', '2026-09-12 14:00:00+03'),
    ('Андрій', 'Ковальчук', 'andrii.kovalchuk@opencrm.ua', '$2b$12$5mR8wT3pL9qK2vN7xF1yB.8dG4hJ6sC0aE9uI2oP7wY3rT5nM1kV9', 'manager', '2026-09-15 09:45:00+03');

INSERT INTO clients (company_name, company_city, contact_first_name, contact_last_name, contact_position, email, created_at) VALUES
    ('ТОВ "Нова Пошта Технолоджі"', 'Київ', 'Тарас', 'Мельник', 'Технічний директор', 'tech@novaposhta.ua', '2026-09-16 10:00:00+03'),
    ('ПрАТ "Київстар Дігітал"', 'Київ', 'Олена', 'Шевченко', 'Керівник цифрових продуктів', 'digital@kyivstar.net', '2026-09-18 11:20:00+03'),
    ('ТОВ "Розетка Маркетплейс"', 'Київ', 'Богдан', 'Коваленко', 'Директор з IT', 'b2b@rozetka.ua', '2026-09-20 15:40:00+03'),
    ('ПП "Агро-Експорт Груп"', 'Вінниця', 'Ірина', 'Бондаренко', 'Комерційний директор', 'sales@agroexport.com.ua', '2026-09-25 09:10:00+03'),
    ('ТОВ "Фармак Інновації"', 'Київ', 'Максим', 'Кравченко', 'Менеджер з партнерств', 'partners@farmak.ua', '2026-10-01 13:00:00+03'),
    ('ТОВ "ДТЕК Енерго Хмарні Рішення"', 'Дніпро', 'Дмитро', 'Коваль', 'Архітектор хмарних систем', 'cloud.solutions@dtek.com', '2026-10-10 11:00:00+03'),
    ('ПрАТ "Київстар Дігітал"', 'Київ', 'Ігор', 'Савченко', 'Фахівець із закупівель', 'procurement@kyivstar.net', '2026-10-12 10:30:00+03');

INSERT INTO client_phones (client_id, phone) VALUES
    (1, '+380501112233'),
    (1, '+380441112200'),
    (2, '+380672223344'),
    (2, '+380442223300'),
    (3, '+380639990011'),
    (4, '+380444445566'),
    (5, '+380505556677'),
    (6, '+380509998877'),
    (7, '+380672229988');

INSERT INTO products (name, category_name, category_description, base_price) VALUES
    ('Впровадження CRM OpenCRM (базовий пакет)', 'Впровадження', 'Розгортання системи та навчання персоналу', 25000.00),
    ('Інтеграція з IP-телефонією та месенджерами', 'Розробка та інтеграції', 'Налаштування зовнішніх сервісів та модулів аналітики', 12000.00),
    ('Річна підписка на хмарну інфраструктуру', 'Хмара та підтримка', 'Хмарний хостинг та цілодобовий технічний супровід', 18000.00),
    ('Розробка індивідуального модуля аналітики', 'Розробка та інтеграції', 'Налаштування зовнішніх сервісів та модулів аналітики', 35000.00),
    ('Пакет технічної підтримки 24/7 (1 місяць)', 'Хмара та підтримка', 'Хмарний хостинг та цілодобовий технічний супровід', 8000.00),
    ('Корпоративний тренінг для персоналу', 'Впровадження', 'Розгортання системи та навчання персоналу', 10000.00),
    ('Налаштування BI-аналітики та дашбордів', 'Розробка та інтеграції', 'Налаштування зовнішніх сервісів та модулів аналітики', 16500.00);

INSERT INTO deals (client_id, manager_id, status, total_amount, created_at, updated_at) VALUES
    (1, 1, 'won', 55000.00, '2026-09-18 12:00:00+03', '2026-10-05 16:30:00+03'),
    (2, 2, 'contract', 71000.00, '2026-09-22 14:15:00+03', '2026-10-12 11:00:00+03'),
    (3, 3, 'negotiation', 43000.00, '2026-09-28 09:30:00+03', '2026-10-15 17:20:00+03'),
    (4, 4, 'negotiation', 35000.00, '2026-10-05 15:00:00+03', '2026-10-16 10:00:00+03'),
    (5, 2, 'lost', 25000.00, '2026-10-08 10:45:00+03', '2026-10-20 18:00:00+03'),
    (6, 2, 'new', 41500.00, '2026-10-11 12:00:00+03', '2026-10-11 12:00:00+03'),
    (7, 3, 'negotiation', 46000.00, '2026-10-14 14:20:00+03', '2026-10-18 16:00:00+03');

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
    (5, 1, 1, 25000.00),
    (6, 1, 1, 25000.00),
    (6, 7, 1, 16500.00),
    (7, 3, 2, 18000.00),
    (7, 6, 1, 10000.00);

INSERT INTO tasks (deal_id, assigned_to, task_type, due_date, status) VALUES
    (3, 3, 'call', '2026-10-25 11:00:00+03', 'completed'),
    (2, 2, 'meeting', '2026-10-26 14:00:00+03', 'pending'),
    (4, 4, 'call', '2026-10-25 16:00:00+03', 'pending'),
    (5, 2, 'email', '2026-10-19 10:00:00+03', 'completed'),
    (NULL, 1, 'meeting', '2026-10-27 10:00:00+03', 'pending'),
    (7, 3, 'email', '2026-10-28 15:00:00+03', 'pending');

INSERT INTO audit_logs (entity_type, entity_id, changed_by, action, old_data, new_data, created_at) VALUES
    ('deal', 1, 1, 'CREATE', NULL, '{"client_id": 1, "manager_id": 1, "status": "new", "total_amount": 55000.00}'::jsonb, '2026-09-18 12:00:00+03'),
    ('deal', 1, 1, 'UPDATE_STATUS', '{"status": "contract"}'::jsonb, '{"status": "won"}'::jsonb, '2026-10-05 16:30:00+03'),
    ('task', 1, 3, 'UPDATE_STATUS', '{"status": "pending"}'::jsonb, '{"status": "completed"}'::jsonb, '2026-10-06 11:00:00+03'),
    ('client', 2, 2, 'UPDATE_DATA', '{"contact_position": "Менеджер"}'::jsonb, '{"contact_position": "Керівник цифрових продуктів"}'::jsonb, '2026-10-08 14:10:00+03'),
    ('deal', 5, 2, 'UPDATE_STATUS', '{"status": "negotiation"}'::jsonb, '{"status": "lost"}'::jsonb, '2026-10-20 18:00:00+03');
