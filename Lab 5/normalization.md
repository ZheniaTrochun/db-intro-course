# Лабораторна робота №5: Нормалізація бази даних

**Дисципліна:** Бази даних  
**Предметна область:** Система обліку клієнтів та угод (OpenCRM)  
**Виконала:** Симоненко Поліна, група ІМ-54  

---

## 1. Мета роботи
Проаналізувати реляційну схему бази даних із лабораторної роботи №2, визначити функціональні залежності (ФЗ), виявити надлишковість даних та аномалії вставки, оновлення й видалення, а також привести схему до **третьої нормальної форми (3НФ)**.

---

## 2. Функціональні залежності (ФЗ) початкової схеми

1. **`users(id, full_name, email, password_hash, role, created_at)`**
   - `id -> {full_name, email, password_hash, role, created_at}`
   - `email -> {id, full_name, password_hash, role, created_at}`
2. **`clients(id, company_name, contact_person, phone, email, created_at)`**
   - `id -> {company_name, contact_person, phone, email, created_at}`
3. **`products(id, name, base_price)`**
   - `id -> {name, base_price}`
   - `name -> {id, base_price}`
4. **`deals(id, client_id, manager_id, status, total_amount, created_at, updated_at)`**
   - `id -> {client_id, manager_id, status, total_amount, created_at, updated_at}`
5. **`deal_products(id, deal_id, product_id, quantity, actual_price)`**
   - `id -> {deal_id, product_id, quantity, actual_price}`
   - `{deal_id, product_id} -> {id, quantity, actual_price}`
6. **`tasks(id, deal_id, assigned_to, task_type, due_date, status)`**
   - `id -> {deal_id, assigned_to, task_type, due_date, status}`
7. **`audit_logs(id, entity_type, entity_id, changed_by, action, old_data, new_data, created_at)`**
   - `id -> {entity_type, entity_id, changed_by, action, old_data, new_data, created_at}`

### Виявлені порушення та аномалії:
- **1НФ:**
  - у `users` поле `full_name` зберігає ім'я та прізвище одним рядком у довільному порядку (неатомарний атрибут);
  - у `clients` поле `contact_person` зберігає прізвище, ім'я та по батькові одним рядком (неатомарний атрибут).
- **2НФ:** у `deals` поле `total_amount` є похідним від позицій у `deal_products` (`SUM(quantity * actual_price)`), що спричиняє надлишковість і аномалію оновлення при зміні товарів, кількості або ціни в угоді.
- **3НФ:** у `clients` назва компанії `company_name` зберігається безпосередньо в кожному записі контактної особи. При появі кількох контактних осіб від одного контрагента назва компанії дублюється, що викликає аномалії вставки, оновлення (перейменування компанії в одному рядку) та видалення (втрата відомостей про компанію при видаленні єдиного контакту).

---

## 3. Покрокова нормалізація (1НФ → 2НФ → 3НФ)

### Крок 1: Перша нормальна форма (1НФ)
- Розділено складене поле `full_name` у `users` на атомарні стовпці `first_name` і `last_name`.
  - *До:* `users(id PK, full_name, email UK, password_hash, role, created_at)`
  - *Після:* `users(id PK, first_name, last_name, email UK, password_hash, role, created_at)`
- Розділено складене поле `contact_person` у `clients` на атомарні стовпці `contact_first_name`, `contact_last_name`, `contact_middle_name`.
  - *До:* `clients(id PK, company_name, contact_person, phone, email, created_at)`
  - *Після:* `clients(id PK, company_name, contact_first_name, contact_last_name, contact_middle_name, phone, email, created_at)`

### Крок 2: Друга нормальна форма (2НФ)
- Перевірено складений кандидат-ключ `(deal_id, product_id)` у `deal_products`: `quantity` та `actual_price` залежать від усього ключа разом (часткових залежностей немає, оскільки довідкові поля товару винесено в `products`).
- Видалено похідне поле `total_amount` із таблиці `deals` для усунення надлишковості та аномалії оновлення.
  - *До:* `deals(id PK, client_id FK, manager_id FK, status, total_amount, created_at, updated_at)`
  - *Після:* `deals(id PK, client_id FK, manager_id FK, status, created_at, updated_at)`

### Крок 3: Третя нормальна форма (3НФ)
- Виділено довідник компаній-контрагентів `companies(id, name, created_at)`, а в `clients` замінено `company_name` на зовнішній ключ `company_id` (`ON DELETE RESTRICT`) і додано обмеження унікальності на `clients.email`.
  - *До:* `clients(id PK, company_name, contact_first_name, contact_last_name, contact_middle_name, phone, email, created_at)`
  - *Після:*
    - `companies(id PK, name UK, created_at)`
    - `clients(id PK, company_id FK -> companies.id, contact_first_name, contact_last_name, contact_middle_name, phone, email UK, created_at)`

**Підсумок:** після виконання 3 кроків усі **8 таблиць** схеми (`users`, `companies`, `clients`, `products`, `deals`, `deal_products`, `tasks`, `audit_logs`) знаходяться у **3НФ**.

---

## 4. Команди `ALTER TABLE` для міграції початкової схеми в 3НФ

```sql
-- 1. Таблиця users (1НФ)
ALTER TABLE users
    ADD COLUMN first_name VARCHAR(100),
    ADD COLUMN last_name VARCHAR(100);

UPDATE users
SET first_name = CASE
        WHEN email IN ('vitalii.hladchenko@opencrm.ua', 'andrii.kovalchuk@opencrm.ua')
            THEN split_part(full_name, ' ', 1)
        ELSE split_part(full_name, ' ', 2)
    END,
    last_name = CASE
        WHEN email IN ('vitalii.hladchenko@opencrm.ua', 'andrii.kovalchuk@opencrm.ua')
            THEN split_part(full_name, ' ', 2)
        ELSE split_part(full_name, ' ', 1)
    END;

ALTER TABLE users
    ALTER COLUMN first_name SET NOT NULL,
    ALTER COLUMN last_name SET NOT NULL,
    DROP COLUMN full_name;

-- 2. Таблиця deals (2НФ: усунення похідного поля total_amount)
ALTER TABLE deals
    DROP COLUMN total_amount;

-- 3. Декомпозиція clients -> companies + clients (1НФ + 3НФ)
CREATE TABLE companies (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO companies (name, created_at)
SELECT company_name, MIN(created_at)
FROM clients
GROUP BY company_name;

ALTER TABLE clients
    ADD COLUMN company_id INT REFERENCES companies(id) ON DELETE RESTRICT,
    ADD COLUMN contact_first_name VARCHAR(100),
    ADD COLUMN contact_last_name VARCHAR(100),
    ADD COLUMN contact_middle_name VARCHAR(100);

UPDATE clients c
SET company_id = co.id,
    contact_last_name = split_part(c.contact_person, ' ', 1),
    contact_first_name = split_part(c.contact_person, ' ', 2),
    contact_middle_name = NULLIF(split_part(c.contact_person, ' ', 3), '')
FROM companies co
WHERE co.name = c.company_name;

ALTER TABLE clients
    ALTER COLUMN company_id SET NOT NULL,
    ALTER COLUMN contact_first_name SET NOT NULL,
    ALTER COLUMN contact_last_name SET NOT NULL,
    ADD CONSTRAINT uq_clients_email UNIQUE (email),
    DROP COLUMN company_name,
    DROP COLUMN contact_person;

CREATE INDEX idx_clients_company_id ON clients(company_id);
```

---

## 5. Оновлена ER-діаграма (3НФ)

```mermaid
erDiagram
    USERS ||--o{ DEALS : "manages (manager_id)"
    USERS ||--o{ TASKS : "assigned_to"
    USERS ||--o{ AUDIT_LOGS : "changed_by"
    COMPANIES ||--o{ CLIENTS : "employs (company_id)"
    CLIENTS ||--o{ DEALS : "participates_in (client_id)"
    DEALS ||--o{ DEAL_PRODUCTS : "contains (deal_id)"
    PRODUCTS ||--o{ DEAL_PRODUCTS : "included_in (product_id)"
    DEALS |o--o{ TASKS : "relates_to (deal_id)"

    USERS {
        int id PK
        string first_name
        string last_name
        string email UK
        string password_hash
        user_role role
        timestamp created_at
    }

    COMPANIES {
        int id PK
        string name UK
        timestamp created_at
    }

    CLIENTS {
        int id PK
        int company_id FK
        string contact_first_name
        string contact_last_name
        string contact_middle_name
        string phone
        string email UK
        timestamp created_at
    }

    PRODUCTS {
        int id PK
        string name UK
        decimal base_price
    }

    DEALS {
        int id PK
        int client_id FK
        int manager_id FK
        deal_status status
        timestamp created_at
        timestamp updated_at
    }

    DEAL_PRODUCTS {
        int id PK
        int deal_id FK
        int product_id FK
        int quantity
        decimal actual_price
    }

    TASKS {
        int id PK
        int deal_id FK
        int assigned_to FK
        task_type task_type
        timestamp due_date
        task_status status
    }

    AUDIT_LOGS {
        int id PK
        string entity_type
        int entity_id
        int changed_by FK
        string action
        jsonb old_data
        jsonb new_data
        timestamp created_at
    }
```

---

## 6. Файли результатів
- [`Lab 5/schema_3nf.sql`](schema_3nf.sql) — SQL DDL-скрипт створення нормалізованої схеми у 3НФ та завантаження тестових даних.
- [`Lab 5/normalization.md`](normalization.md) — звіт із функціональними залежностями та покроковим описом нормалізації.
