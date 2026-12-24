-- Тестові дані для нормалізованої бази даних OpenCRM (3NF)
-- Лабораторна робота №5: Нормалізація бази даних

-- 1. Співробітники компанії
INSERT INTO users (full_name, email, password_hash, role, created_at) VALUES
    ('Рубан Олексій', 'oleksii.ruban@opencrm.ua', '$2b$12$e8YQ5FvX1xK8dJ.0qP9h6u3fE7aK5bL8cM9n0oP1qR2sT3uV4wX5y', 'admin', '2026-09-01 09:00:00+03'),
    ('Віталій Гладченко', 'vitalii.hladchenko@opencrm.ua', '$2b$12$K1rT5mY8zP3wQ6vX9sA2b.4cD7eF0gH3jK6mN9pQ2sU5wX8yA1b2c', 'manager', '2026-09-05 10:15:00+03'),
    ('Симоненко Поліна', 'polina.symonenko@opencrm.ua', '$2b$12$L2sU6nZ9aQ4xR7wY0tB3c.5dE8fG1hI4kL7nO0qR3tV6xY9zB2c3d', 'manager', '2026-09-10 11:30:00+03'),
    ('Грищенко Ілля', 'illia.hryshchenko@opencrm.ua', '$2b$12$M3tV7oA0bR5yS8xZ1uC4d.6eF9gH2iJ5lM8oP1rS4uW7yZ0aC3d4e', 'manager', '2026-09-12 14:00:00+03'),
    ('Андрій Ковальчук', 'andrii.kovalchuk@opencrm.ua', '$2b$12$N4uW8pB1cS6zT9yA2vD5e.7fG0hI3jK6mN9pQ2sT5vX8zA1bD4e5f', 'manager', '2026-09-15 09:45:00+03');

-- 2. Компанії-клієнти
INSERT INTO clients (company_name, created_at) VALUES
    ('ТОВ «Нова Пошта Технолоджі»', '2026-09-16 10:00:00+03'),
    ('ПрАТ «Київстар Дігітал»', '2026-09-18 11:20:00+03'),
    ('ТОВ «Розетка Маркетплейс»', '2026-09-20 15:40:00+03'),
    ('ПП «Агро-Експорт Груп»', '2026-09-25 09:10:00+03'),
    ('ТОВ «Фармак Інновації»', '2026-10-01 13:00:00+03');

-- 3. Контактні особи клієнтів (атомарні ПІБ, посада, телефон, email)
INSERT INTO client_contacts (client_id, full_name, position, phone, email, is_primary, created_at) VALUES
    (1, 'Мельник Тарас Григорович', 'Керівник ІТ-відділу', '+380501112233', 'tech@novaposhta.ua', TRUE, '2026-09-16 10:00:00+03'),
    (2, 'Шевченко Олена Вікторівна', 'Операційний директор', '+380672223344', 'digital@kyivstar.net', TRUE, '2026-09-18 11:20:00+03'),
    (2, 'Сидоренко Олег Петрович', 'Менеджер із закупівель', '+380672223399', 'procurement@kyivstar.net', FALSE, '2026-10-02 12:00:00+03'),
    (3, 'Коваленко Богдан Ігорович', 'Директор з IT', '+380633334455', 'b2b@rozetka.ua', TRUE, '2026-09-20 15:40:00+03'),
    (4, 'Бондаренко Ірина Сергіївна', 'Комерційний директор', '+380444445566', 'sales@agroexport.com.ua', TRUE, '2026-09-25 09:10:00+03'),
    (5, 'Кравченко Максим Юрійович', 'Керівник проєктів', '+380505556677', 'partners@farmak.ua', TRUE, '2026-10-01 13:00:00+03');

-- 4. Каталог товарів та сервісів
INSERT INTO products (name, base_price) VALUES
    ('Впровадження CRM OpenCRM (базовий пакет)', 25000.00),
    ('Інтеграція з IP-телефонією та месенджерами', 12000.00),
    ('Річна підписка на хмарну інфраструктуру', 18000.00),
    ('Розробка індивідуального модуля аналітики', 35000.00),
    ('Пакет технічної підтримки 24/7 (1 місяць)', 8000.00),
    ('Корпоративний тренінг для персоналу', 10000.00);

-- 5. Угоди у воронці продажів (без надлишкового total_amount)
INSERT INTO deals (client_id, manager_id, status, created_at, updated_at) VALUES
    (1, 1, 'won', '2026-09-18 12:00:00+03', '2026-10-05 16:30:00+03'),
    (2, 2, 'contract', '2026-09-22 14:15:00+03', '2026-10-12 11:00:00+03'),
    (3, 3, 'negotiation', '2026-09-28 09:30:00+03', '2026-10-15 17:20:00+03'),
    (4, 4, 'new', '2026-10-05 15:00:00+03', '2026-10-05 15:00:00+03'),
    (5, 2, 'lost', '2026-10-08 10:45:00+03', '2026-10-20 18:00:00+03');

-- 6. Товари в угодах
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

-- 7. Завдання співробітників
INSERT INTO tasks (deal_id, assigned_to, task_type, due_date, status) VALUES
    (3, 3, 'call', CURRENT_TIMESTAMP + INTERVAL '1 day', 'pending'),
    (2, 2, 'meeting', CURRENT_TIMESTAMP + INTERVAL '2 days', 'pending'),
    (1, 1, 'email', CURRENT_TIMESTAMP - INTERVAL '3 days', 'completed'),
    (4, 4, 'call', CURRENT_TIMESTAMP + INTERVAL '4 hours', 'pending'),
    (5, 2, 'email', CURRENT_TIMESTAMP - INTERVAL '5 days', 'completed'),
    (NULL, 1, 'meeting', CURRENT_TIMESTAMP + INTERVAL '3 days', 'pending');

-- 8. Заголовки подій журналу аудиту
INSERT INTO audit_logs (entity_type, entity_id, changed_by, action, created_at) VALUES
    ('deal', 1, 1, 'CREATE', '2026-09-18 12:00:00+03'),
    ('deal', 1, 1, 'UPDATE_STATUS', '2026-10-05 16:30:00+03'),
    ('task', 3, 1, 'UPDATE_STATUS', '2026-10-06 11:00:00+03'),
    ('client_contact', 2, 2, 'UPDATE_DATA', '2026-10-08 14:10:00+03'),
    ('deal', 5, 2, 'UPDATE_STATUS', '2026-10-20 18:00:00+03');

-- 9. Деталізація змін по полях (атомарні значення у 3NF)
INSERT INTO audit_log_changes (audit_log_id, field_name, old_value, new_value) VALUES
    (1, 'client_id', NULL, '1'),
    (1, 'manager_id', NULL, '1'),
    (1, 'status', NULL, 'new'),
    (2, 'status', 'contract', 'won'),
    (3, 'status', 'pending', 'completed'),
    (4, 'full_name', 'Шевченко Олена', 'Шевченко Олена Вікторівна'),
    (5, 'status', 'negotiation', 'lost'),
    (5, 'reason', NULL, 'перевищення бюджету клієнта');

-- 10. Контрольний запит перевірки нормалізованої схеми
SELECT
    c.company_name,
    cc.full_name AS primary_contact,
    cc.position,
    u.full_name AS manager_name,
    v.status,
    v.total_amount
FROM v_deals_summary v
JOIN clients c ON v.client_id = c.id
JOIN client_contacts cc ON c.id = cc.client_id AND cc.is_primary = TRUE
JOIN users u ON v.manager_id = u.id
ORDER BY v.total_amount DESC;
