# Лабораторна робота №5: Нормалізація бази даних

**Дисципліна:** Бази даних (КПІ)  
**Предметна область:** OpenCRM (Система управління взаємовідносинами з клієнтами)  
**Виконав:** Гладченко Віталій (група ІМ-54)  
**Команда проєкту:** Рубан Олексій, Гладченко Віталій, Симоненко Поліна, Грищенко Ілля

---

## 1. Мета роботи
- Аналіз поточної реляційної схеми бази даних **OpenCRM** (з Лабораторної роботи №2) та тестових даних (з Лабораторних робіт №2–4) на предмет надлишковості та аномалій вставки, оновлення й видалення.
- Визначення повного мінімального набору **функціональних залежностей (ФЗ)** для кожної таблиці початкової схеми.
- Оцінка найвищої нормальної форми (`1NF`, `2NF`, `3NF`) кожної таблиці початкової схеми та виявлення порушень.
- Покрокова нормалізація проблемних таблиць (`1NF → 2NF → 3NF`) із документуванням команд `ALTER TABLE` та формуванням фінальних DDL-скриптів у `3NF`.
- Оновлення ER-діаграми відповідно до нормалізованої структури бази даних.

---

## 2. Аналіз початкової схеми (Лабораторна робота №2)

Початкова схема `Lab 2/schema.sql` містить 7 таблиць:
1. `users (id, full_name, email, password_hash, role, created_at)`
2. `clients (id, company_name, contact_person, phone, email, created_at)`
3. `products (id, name, base_price)`
4. `deals (id, client_id, manager_id, status, total_amount, created_at, updated_at)`
5. `deal_products (id, deal_id, product_id, quantity, actual_price)`
6. `tasks (id, deal_id, assigned_to, task_type, due_date, status)`
7. `audit_logs (id, entity_type, entity_id, changed_by, action, old_data, new_data, created_at)`

---

## 3. Функціональні залежності (ФЗ) початкової схеми (мінімальний набір)

1. **`users`** (потенційні ключі: `id`, `email`):
   - `id → full_name, email, password_hash, role, created_at`
   - `email → id, full_name, password_hash, role, created_at`

2. **`clients`** (первинний ключ: `id`):
   - `id → company_name, contact_person, phone, email, created_at`
   - `company_name → created_at` (характеризує компанію, а не контактну особу)
   - `(company_name, contact_person) → phone, email` (телефон і пошта належать конкретній контактній особі компанії, а не компанії загалом)

3. **`products`** (потенційні ключі: `id`, `name`):
   - `id → name, base_price`
   - `name → id, base_price`

4. **`deals`** (первинний ключ: `id`):
   - `id → client_id, manager_id, status, total_amount, created_at, updated_at`
   - *Додатково (міжтаблична похідна залежність):* `total_amount` повністю визначається агрегацією рядків `deal_products` для відповідного `deal_id`: `SUM(quantity * actual_price)`.

5. **`deal_products`** (потенційні ключі: `id`, `(deal_id, product_id)`):
   - `id → deal_id, product_id, quantity, actual_price`
   - `(deal_id, product_id) → id, quantity, actual_price`

6. **`tasks`** (первинний ключ: `id`):
   - `id → deal_id, assigned_to, task_type, due_date, status`

7. **`audit_logs`** (первинний ключ: `id`):
   - `id → entity_type, entity_id, changed_by, action, old_data, new_data, created_at`
   - Стовпці `old_data` та `new_data` типу `JSONB` містять складені структури (кілька пар `ключ: значення` в одній комірці).

---

## 4. Оцінка нормальних форм початкової схеми та виявлені аномалії

| Таблиця | Поточна НФ | Виявлені порушення та аномалії |
| :--- | :--- | :--- |
| `users` | **3NF** | Порушень немає: усі атрибути атомарні, ключ простий, транзитивні залежності відсутні. |
| `products` | **3NF** | Порушень немає: усі атрибути атомарні, `base_price` залежить лише від ключа. |
| `deal_products` | **3NF** | Порушень немає: `quantity` та `actual_price` залежать від усього складеного ключа `(deal_id, product_id)` (немає часткової залежності, оскільки назва товару та `base_price` винесені в `products`). |
| `tasks` | **3NF** | Порушень немає: усі атрибути атомарні та залежать лише від `id`. |
| **`clients`** | **Порушує 1NF та 3NF** | **1NF:** У тестових даних `contact_person` змішує ПІБ і посаду (`'Коваленко Богдан Ігорович (Директор з IT)'`). Також у таблиці змішані дві сутності (компанія та її контактна особа).<br>**3NF (транзитивна залежність та аномалії):** `phone` та `email` характеризують контактну особу, а не саму компанію (`id → contact_person → phone, email`). Якщо в однієї компанії кілька контактних осіб (або змінюється основний контакт), доводиться дублювати рядок компанії (аномалія вставки/оновлення) або втрачати історію компанії при видаленні контакту (аномалія видалення). |
| **`deals`** | **2NF / 3NF (надлишковість)** | `total_amount` є похідним (обчислюваним) атрибутом від `deal_products`. При зміні `quantity` або `actual_price` у `deal_products` без синхронного перерахунку `deals.total_amount` виникає **аномалія оновлення** (розбіжність сум). |
| **`audit_logs`** | **Ненормалізована (порушує 1NF)** | **1NF:** Стовпці `old_data` та `new_data` (`JSONB`) зберігають множину атрибутів у межах одного поля (наприклад, `'{"status": "lost", "reason": "перевищення бюджету клієнта"}'`). Неможливо декларативно накладати обмеження на окремі змінені поля без розбору JSON. |

---

## 5. Покрокова нормалізація (1NF → 2NF → 3NF)

### 5.1. Нормалізація таблиці `clients`

#### Оригінальний дизайн
`clients (id PK, company_name, contact_person, phone, email, created_at)`

#### Крок 1 → 1NF (забезпечення атомарності атрибутів)
Відокремлюємо посаду від ПІБ контактної особи (`contact_person` → `contact_full_name`, `contact_position`), щоб кожен стовпець містив одне атомарне значення:
- `clients_1nf (id PK, company_name, contact_full_name, contact_position, phone, email, created_at)`

#### Крок 2 → 2NF (перевірка повної залежності від ключа)
Первинний ключ `id` простий (не складений), отже часткових залежностей від частини ключа немає. Таблиця перебуває у `2NF`, але все ще містить змішані сутності (компанія + контакт).

#### Крок 3 → 3NF (усунення транзитивної залежності та розділення сутностей)
Виділяємо атрибути контактної особи (`full_name`, `position`, `phone`, `email`), які залежать від контакту, а не від компанії, в окрему таблицю `client_contacts` зі зв'язком `1:N`:
- **`clients`** `(id PK, company_name UK, created_at)`
- **`client_contacts`** `(id PK, client_id FK → clients.id, full_name, position, phone, email, is_primary, created_at, UNIQUE(client_id, email))`

**Чому це усуває аномалії:**
- Аномалія вставки: можна додати компанію без контакту або додати кілька контактів одній компанії без дублювання `company_name`.
- Аномалія оновлення: зміна телефону чи пошти контакту відбувається в одному рядку `client_contacts`.
- Аномалія видалення: видалення контактної особи не призводить до втрати запису про саму компанію-клієнта.

**Команди `ALTER TABLE`:**
```sql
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

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS chk_clients_email,
    DROP COLUMN contact_person,
    DROP COLUMN phone,
    DROP COLUMN email,
    ADD CONSTRAINT uq_clients_company_name UNIQUE (company_name);
```

---

### 5.2. Нормалізація таблиці `deals`

#### Оригінальний дизайн
`deals (id PK, client_id FK, manager_id FK, status, total_amount, created_at, updated_at)`

#### Етап нормалізації (1NF → 2NF → 3NF)
Усі стовпці вже атомарні (`1NF`), первинний ключ простий (`2NF`), проте `total_amount` є похідним атрибутом від `deal_products` (`SUM(quantity * actual_price)`). Для дотримання суворої `3NF` та виключення розсинхронізації даних при модифікації позицій угоди видаляємо `total_amount` зі збережуваної таблиці та переносимо його обчислення в представлення `v_deals_summary`.

**Фінальний дизайн (`3NF`):**
- **`deals`** `(id PK, client_id FK → clients.id, manager_id FK → users.id, status, created_at, updated_at)`
- **`v_deals_summary`** (VIEW: `id, client_id, manager_id, status, total_amount, created_at, updated_at`)

**Команда `ALTER TABLE`:**
```sql
ALTER TABLE deals
    DROP COLUMN total_amount;
```

---

### 5.3. Нормалізація таблиці `audit_logs`

#### Оригінальний дизайн
`audit_logs (id PK, entity_type, entity_id, changed_by FK, action, old_data JSONB, new_data JSONB, created_at)`

#### Крок 1 → 1NF (усунення неатомарних JSONB-груп)
Розгортаємо об'єкти `old_data` та `new_data` у окремі рядки за назвою зміненого поля (`field_name`), створивши структуру заголовка події та її деталізації:
- `audit_logs_1nf (id, entity_type, entity_id, changed_by, action, created_at, field_name, old_value, new_value)` з ключем `(id, field_name)`.

#### Крок 2 → 2NF (усунення часткових залежностей від складеного ключа)
У таблиці `audit_logs_1nf` атрибути `entity_type, entity_id, changed_by, action, created_at` залежать лише від `id` (частини складеного ключа `(id, field_name)`), тоді як `old_value, new_value` залежать від усього ключа `(id, field_name)`. Розділяємо таблицю на дві:
- **`audit_logs`** `(id PK, entity_type, entity_id, changed_by FK → users.id, action, created_at)`
- **`audit_log_changes`** `(id PK, audit_log_id FK → audit_logs.id, field_name, old_value, new_value, UNIQUE(audit_log_id, field_name))`

#### Крок 3 → 3NF
В обох отриманих таблицях усі неключові атрибути атомарні, залежать виключно від повного первинного ключа та не мають транзитивних залежностей — схема перебуває у `3NF`.

**Чому це усуває аномалії:**
Кожна зміна поля зберігається атомарно, що дозволяє легко будувати індекси, фільтрувати історію за конкретним `field_name` без JSON-операторів та уникати дублювання заголовка події для кожного зміненого поля.

**Команди `ALTER TABLE`:**
```sql
CREATE TABLE audit_log_changes (
    id SERIAL PRIMARY KEY,
    audit_log_id INT NOT NULL REFERENCES audit_logs(id) ON DELETE CASCADE,
    field_name VARCHAR(100) NOT NULL,
    old_value TEXT,
    new_value TEXT,
    CONSTRAINT uq_audit_log_field UNIQUE (audit_log_id, field_name)
);

ALTER TABLE audit_logs
    DROP COLUMN old_data,
    DROP COLUMN new_data;
```

---

## 6. Оновлена ER-діаграма (3NF)

![Оновлена ER-діаграма OpenCRM (3NF)](erDiagram.png)

```mermaid
erDiagram
    USERS ||--o{ DEALS : "manages (manager_id)"
    USERS ||--o{ TASKS : "assigned_to"
    USERS ||--o{ AUDIT_LOGS : "changed_by"
    CLIENTS ||--o{ CLIENT_CONTACTS : "has (client_id)"
    CLIENTS ||--o{ DEALS : "participates_in (client_id)"
    DEALS ||--o{ DEAL_PRODUCTS : "contains (deal_id)"
    PRODUCTS ||--o{ DEAL_PRODUCTS : "included_in (product_id)"
    DEALS |o--o{ TASKS : "relates_to (deal_id)"
    AUDIT_LOGS ||--o{ AUDIT_LOG_CHANGES : "details (audit_log_id)"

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
        string company_name UK
        timestamp created_at
    }

    CLIENT_CONTACTS {
        int id PK
        int client_id FK
        string full_name
        string position
        string phone
        string email
        boolean is_primary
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
        timestamp created_at
    }

    AUDIT_LOG_CHANGES {
        int id PK
        int audit_log_id FK
        string field_name
        text old_value
        text new_value
    }
```

---

## 7. Артефакти лабораторної роботи
- [`schema.sql`](schema.sql) — повний DDL-скрипт переробленої схеми OpenCRM у `3NF` (включаючи `DROP TABLE`, `CREATE TABLE`, `CREATE INDEX`, `CREATE VIEW v_deals_summary`).
- [`alter_migration.sql`](alter_migration.sql) — міграційний скрипт з командами `ALTER TABLE` для оновлення схеми з Лабораторної роботи №2 без втрати даних.
- [`data.sql`](data.sql) — оновлені тестові дані для `3NF`-схеми та контрольний `SELECT`-запит із використанням `client_contacts` і `v_deals_summary`.
- [`erDiagram.png`](erDiagram.png) — оновлена ER-діаграма нормалізованої бази даних.
