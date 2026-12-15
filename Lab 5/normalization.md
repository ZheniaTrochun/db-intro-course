# Лабораторна робота №5: Нормалізація бази даних

**Дисципліна:** Бази даних 
**Предметна область:** Система обліку клієнтів та угод (CRM)  
**Виконав:** Грищенко Ілля Євгенович, група ІМ-54  

---

## 1. Мета роботи
Проаналізувати реляційну схему бази даних із лабораторної роботи №2, визначити функціональні залежності (ФЗ), виявити надлишковість та аномалії вставки, оновлення і видалення, та привести схему до **третьої нормальної форми (3НФ)**.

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
- **1НФ:** у `clients` поле `contact_person` зберігає прізвище, ім'я та по батькові одним рядком (неатомарний атрибут).
- **2НФ:** у `deals` поле `total_amount` дублює суму товарів з `deal_products` (`SUM(quantity * actual_price)`), що створює аномалію оновлення при зміні складу позицій.
- **3НФ:** у `deals` статус зберігався без окремого довідника у вигляді `ENUM`, що створювало аномалію вставки при додаванні нових етапів воронки.

---

## 3. Покрокова нормалізація (1НФ → 2НФ → 3НФ)

### Крок 1: Перша нормальна форма (1НФ)
- Розділено неатомарне поле `contact_person` у таблиці `clients` на два атомарних поля `first_name` і `last_name`.
  - *До:* `clients(id PK, company_name, contact_person, phone, email, created_at)`
  - *Після:* `clients(id PK, company_name, first_name, last_name, phone, email, created_at)`

### Крок 2: Друга нормальна форма (2НФ)
- Перевірено складений ключ `(deal_id, product_id)` у `deal_products`: `quantity` та `actual_price` залежать від усього ключа разом (часткових залежностей немає).
- Видалено похідне поле `total_amount` із таблиці `deals` для усунення надлишковості та аномалії оновлення.
  - *До:* `deals(id PK, client_id FK, manager_id FK, status, total_amount, created_at, updated_at)`
  - *Після:* `deals(id PK, client_id FK, manager_id FK, status, created_at, updated_at)`

### Крок 3: Третя нормальна форма (3НФ)
- Винесено статуси угод у довідник `deal_statuses(id, name)`, а в `deals` замінено `status` на зовнішній ключ `status_id`.
  - *До:* `deals(id PK, client_id FK, manager_id FK, status, created_at, updated_at)`
  - *Після:*
    - `deal_statuses(id PK, name UNIQUE)`
    - `deals(id PK, client_id FK, manager_id FK, status_id FK -> deal_statuses.id, created_at, updated_at)`

**Підсумок:** після виконання 3 кроків усі 8 таблиць знаходяться у **3НФ**.

---

## 4. Команди `ALTER TABLE` для міграції початкової схеми в 3НФ

```sql
-- 1. Таблиця clients (1НФ)
ALTER TABLE clients
    ADD COLUMN first_name VARCHAR(100),
    ADD COLUMN last_name VARCHAR(100);

UPDATE clients
SET first_name = split_part(contact_person, ' ', 2),
    last_name  = split_part(contact_person, ' ', 1);

ALTER TABLE clients
    ALTER COLUMN first_name SET NOT NULL,
    ALTER COLUMN last_name SET NOT NULL,
    DROP COLUMN contact_person;

-- 2. Довідник deal_statuses та таблиця deals (2НФ + 3НФ)
CREATE TABLE deal_statuses (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO deal_statuses (name) VALUES
    ('new'), ('negotiation'), ('contract'), ('won'), ('lost');

ALTER TABLE deals
    DROP COLUMN total_amount,
    ADD COLUMN status_id INT REFERENCES deal_statuses(id) ON DELETE RESTRICT;

UPDATE deals d
SET status_id = ds.id
FROM deal_statuses ds
WHERE d.status::text = ds.name;

ALTER TABLE deals
    ALTER COLUMN status_id SET NOT NULL,
    DROP COLUMN status;
```

---

## 5. Оновлена ER-діаграма (3НФ)

```mermaid
erDiagram
    USERS ||--o{ DEALS : "manages (manager_id)"
    USERS ||--o{ TASKS : "assigned_to"
    USERS ||--o{ AUDIT_LOGS : "changed_by"
    CLIENTS ||--o{ DEALS : "participates_in (client_id)"
    DEAL_STATUSES ||--o{ DEALS : "defines_status (status_id)"
    DEALS ||--o{ DEAL_PRODUCTS : "contains (deal_id)"
    PRODUCTS ||--o{ DEAL_PRODUCTS : "included_in (product_id)"
    DEALS |o--o{ TASKS : "relates_to (deal_id)"

    USERS {
        int id PK
        string full_name
        string email UK
        string password_hash
        user_role role
        timestamp created_at
    }

    CLIENTS {
        int id PK
        string company_name
        string first_name
        string last_name
        string phone
        string email
        timestamp created_at
    }

    PRODUCTS {
        int id PK
        string name UK
        decimal base_price
    }

    DEAL_STATUSES {
        int id PK
        string name UK
    }

    DEALS {
        int id PK
        int client_id FK
        int manager_id FK
        int status_id FK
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