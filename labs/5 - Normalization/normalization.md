# Лабораторна робота №5: Нормалізація бази даних OpenCRM

**Виконав:** Рубан Олексій Андрійович (група ІМ-54)  
**Предметна область:** OpenCRM  

---

## 1. Огляд початкової схеми та виявлені аномалії

Схема OpenCRM із Лабораторної роботи №2 проєктувалася вже з окремим каталогом `products`, тому більшість таблиць у ній одразу були близькими до 2НФ-3НФ. Щоб повноцінно пройти всі етапи `0НФ -> 1НФ -> 2НФ -> 3НФ`, за відправну точку взято нашу базову схему з Лаб 2 з урахуванням типового «сирого» розширення даними клієнтів (міста компаній, кілька контактних телефонів) та специфікації замовлень (коли реквізити товару й категорії записуються прямо в позиції угоди). Окремо в Розділі 4 наведено прямий міграційний скрипт `ALTER TABLE` саме для живої бази з Лаб 2 із перевіркою збереження даних.

При детальному розборі стовпців і тестових рядків виявлено три групи порушень:

1. **Неатомарні поля та повторювані телефони клієнта (порушення 1НФ):**
   * **Таблиця `users`:** поле `full_name` зберігає ім'я та прізвище одним рядком, ще й у різному порядку запису (`'Рубан Олексій'`, `'Віталій Гладченко'`). Через це неможливо коректно сортувати чи фільтрувати співробітників за прізвищем без парсингу рядків.
   * **Таблиця `clients`:** поле `contact_person` склеює ПІБ і посаду представника (`'Коваленко Богдан (Директор з IT)'`). Якщо у клієнта є і мобільний, і міський робочий номери, їх доводиться або записувати списком через кому в `phone`, або дублювати весь рядок клієнта.
2. **Часткова залежність даних товару в позиціях угоди (порушення 2НФ):**
   * **Таблиця `deal_products`:** за складеного ключа `(deal_id, product_id)` збереження в цій таблиці полів самого товару (`product_name`, `category_name`, `category_description`, `base_price`) створює залежність лише від частини ключа (`product_id`).
   * **Аномалія вставки:** неможливо додати новий сервіс чи товар у прейскурант, поки його не включать хоча б в одну угоду (`deal_id` не може бути `NULL`).
   * **Аномалія оновлення:** при зміні базової ціни або назви послуги доводиться оновлювати всі рядки угод, де вона зустрічається, інакше виникне розсинхрон.
   * **Аномалія видалення:** видалення єдиної угоди з певним товаром повністю стирає з бази інформацію про сам товар.
3. **Транзитивні залежності між неключовими атрибутами (порушення 3НФ):**
   * **Компанії в `clients`:** разом із контактною особою зберігаються атрибути її юридичної особи (`company_name`, `company_city`). Коли від однієї компанії (наприклад, `ПрАТ "Київстар Дігітал"`) працюють двоє контактних осіб (клієнти `id = 2` та `id = 7`), назва компанії й місто дублюються.
   * **Категорії в `products`:** опис категорії `category_description` залежить від `category_name`, а не напряму від `product_id`, тому повторюється в кожному товарі цієї категорії.
   * **Зайвий сурогатний ключ у `deal_products`:** у Лаб 2 поверх уже унікальної пари `UNIQUE (deal_id, product_id)` використовувався штучний `id SERIAL`, який сам по собі не несе доменного змісту.

---

## 2. Функціональні залежності та оцінка нормальних форм

Мінімальний набір функціональних залежностей (ФЗ) для початкового стану схеми:

* **`users`** (кандидат-ключі: `id`, `email`):
  * `id -> full_name, email, password_hash, role, created_at`
  * `email -> id`
* **`clients`** (кандидат-ключі: `id`, `email`):
  * `id -> company_name, company_city, contact_person, phone_numbers, email, created_at`
  * `email -> id`
  * `company_name -> company_city` (транзитивна залежність через неключовий атрибут: `id -> company_name -> company_city`)
* **`deals`** (ключ: `id`):
  * `id -> client_id, manager_id, status, total_amount, created_at, updated_at`
* **`deal_products`** (складений ключ: `(deal_id, product_id)`):
  * `(deal_id, product_id) -> quantity, actual_price` (повна залежність від усього складеного ключа; `actual_price` фіксує ціну продажу саме в цій угоді з урахуванням знижки)
  * `product_id -> product_name, category_name, base_price` (часткова залежність тільки від частини ключа)
  * `category_name -> category_description` (транзитивна залежність)
* **`tasks`** (ключ: `id`):
  * `id -> deal_id, assigned_to, task_type, due_date, status`
* **`audit_logs`** (ключ: `id`):
  * `id -> entity_type, entity_id, changed_by, action, old_data, new_data, created_at` (поля `old_data` і `new_data` типу `JSONB` зберігають незмінний історичний зліпок події на момент зміни і не використовуються для реляційних зв'язків, тому не декомпозуються).

### Оцінка початкових нормальних форм по таблицях

| Таблиця | Поточна НФ | Пояснення порушень |
| :--- | :--- | :--- |
| `users` | **0НФ** (не в 1НФ) | Складене поле `full_name` містить одночасно ім'я та прізвище у довільному порядку. |
| `clients` | **0НФ** (не в 1НФ) | Склеєне поле `contact_person` (ПІБ + посада), кілька телефонів на клієнта + транзитивна залежність `id -> company_name -> company_city`. |
| `deal_products` | **1НФ** (не в 2НФ) | Атрибути атомарні, але `product_name`, `category_name`, `category_description`, `base_price` залежать лише від `product_id` (частини ключа `(deal_id, product_id)`). |
| `deals` | **3НФ** | Усі поля атомарні, ключ простий (`id`), неключові стовпці залежать тільки від `id`. |
| `tasks` | **3НФ** | Усі поля атомарні, простий ключ `id`, транзитивних залежностей немає. |
| `audit_logs` | **3НФ** | Простий ключ `id`, усі атрибути запису логу прямо залежать від `id`. |

**Загальний висновок по початковій схемі:** база **не перебуває у 1НФ** (через таблиці `users` та `clients`), оскільки рівень нормалізації всієї схеми визначається її найменш нормалізованою таблицею.

*Примітка щодо поля `deals.total_amount`:* у межах самої таблиці `deals` залежність `id -> total_amount` не порушує 3НФ, але міжтаблично це обчислювана сума позицій `SUM(quantity * actual_price)` із `deal_products`. У попередніх роботах ми свідомо зберігали її як кешоване поле для швидкого відображення воронки угод; на етапі Лабораторної №6 (після додавання окремої таблиці фактичних оплат `payments`) це дублююче поле прибирається окремою міграцією.

---

## 3. Покрокова нормалізація (1НФ -> 2НФ -> 3НФ)

### Крок 1. Перехід до Першої нормальної форми (1НФ)

1. **Розбиття ПІБ у `users`:** замінюємо `full_name` на два окремі атомарні стовпці `first_name` та `last_name`.
2. **Розбиття контактних даних у `clients`:** розділяємо `contact_person` на `contact_first_name`, `contact_last_name` та `contact_position`.
3. **Винесення телефонів у `client_phones`:** щоб не зберігати кілька номерів в одному текстовому полі й не дублювати картку клієнта, створюємо таблицю `client_phones` зі складеним первинним ключем `(client_id, phone)`.
4. **Природний складений ключ у `deal_products`:** прибираємо штучний `id` і фіксуємо `PRIMARY KEY (deal_id, product_id)`.

**Отримані змінені таблиці у 1НФ** (повний скрипт: [`1nf.sql`](1nf.sql)):
* `users` (**PK:** `id`, `first_name`, `last_name`, `email` **UQ**, `password_hash`, `role`, `created_at`) - вже відповідає 3НФ.
* `clients` (**PK:** `id`, `company_name`, `company_city`, `contact_first_name`, `contact_last_name`, `contact_position`, `email` **UQ**, `created_at`) - у 1НФ та 2НФ (ключ простий), але порушує 3НФ.
* `client_phones` (**PK:** `(client_id, phone)`, **FK:** `client_id -> clients.id`) - вже у 3НФ.
* `deal_products` (**PK:** `(deal_id, product_id)`, **FK:** `deal_id -> deals.id`, `product_name`, `category_name`, `category_description`, `base_price`, `quantity`, `actual_price`) - у 1НФ, але порушує 2НФ.

![ER-діаграма 1НФ](erDiagram_1nf.png)

---

### Крок 2. Перехід від 1НФ до Другої нормальної форми (2НФ)

1. **Декомпозиція `deal_products`:** виносимо всі атрибути, які залежать тільки від `product_id` (`product_name`, `category_name`, `category_description`, `base_price`), в окрему таблицю каталогу `products`.
2. **Очищення позицій угоди:** у `deal_products` залишаються лише `quantity` та історична ціна продажу `actual_price`, які залежать від усього складеного ключа `(deal_id, product_id)`. Це одразу прибирає аномалію вставки: у таблиці `products` тепер зберігається позиція `id = 5` («Пакет технічної підтримки 24/7»), якої ще немає в жодній угоді.

**Отримані змінені таблиці у 2НФ** (повний скрипт: [`2nf.sql`](2nf.sql)):
* `products` (**PK:** `id`, `name` **UQ**, `category_name`, `category_description`, `base_price`) - у 2НФ, але має транзитивну залежність категорії (порушує 3НФ).
* `deal_products` (**PK:** `(deal_id, product_id)`, **FK:** `deal_id -> deals.id`, **FK:** `product_id -> products.id`, `quantity`, `actual_price`) - повністю у 3НФ.

![ER-діаграма 2НФ](erDiagram_2nf.png)

---

### Крок 3. Перехід від 2НФ до Третьої нормальної форми (3НФ)

1. **Виділення компаній (`clients -> companies`):** усуваємо транзитивну залежність `id -> company_name -> company_city`. Створюємо таблицю `companies`, а в `clients` залишаємо зовнішній ключ `company_id`. Тепер `ПрАТ "Київстар Дігітал"` зберігається в базі одним записом (`company_id = 2`), на який посилаються обидва її представники (`clients.id = 2` та `clients.id = 7`).
2. **Виділення категорій (`products -> product_categories`):** усуваємо транзитивну залежність `id -> category_name -> category_description`. Виносимо назву та опис категорії в довідник `product_categories`, а в `products` залишаємо `category_id`.

**Нові та оновлені таблиці у 3НФ** (повний скрипт: [`3nf.sql`](3nf.sql)):
* `companies` (**PK:** `id`, `company_name` **UQ**, `company_city`)
* `clients` (**PK:** `id`, **FK:** `company_id -> companies.id`, `contact_first_name`, `contact_last_name`, `contact_position`, `email` **UQ**, `created_at`)
* `product_categories` (**PK:** `id`, `category_name` **UQ**, `category_description`)
* `products` (**PK:** `id`, **FK:** `category_id -> product_categories.id`, `name` **UQ**, `base_price`)

Після третього кроку всі **10 таблиць** схеми перебувають у **3НФ** (і водночас у BCNF, оскільки всі потенційні ключі `id`, `email`, `company_name`, `category_name`, `products.name` та складені первинні ключі є детермінантами кожної нетривіальної залежності).

![ER-діаграма 3НФ](erDiagram_3nf.png)

---

## 4. Міграція існуючої бази з Лаб 2 до 3НФ (`ALTER TABLE`) та перевірка без втрат

Нижче наведено перевірений на PostgreSQL 17.5 скрипт переходу живої бази даних із Лабораторної №2 (`Lab 2/schema.sql` + `Lab 2/data.sql`) до фінальної структури 3НФ без видалення накопичених даних:

```sql
-- Контрольний знімок клієнтів перед декомпозицією для перевірки без втрат
CREATE TEMP TABLE snap_clients AS
SELECT id, company_name, phone, email FROM clients;

-- 1. Таблиця users: розбиття full_name на first_name і last_name
-- (у Lab 2 два рядки були записані у форматі "Ім'я Прізвище", решта - "Прізвище Ім'я")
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

-- 2. Декомпозиція clients -> companies + client_phones + clients
CREATE TABLE companies (
    id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL UNIQUE,
    company_city VARCHAR(100) NOT NULL DEFAULT 'Київ'
);

INSERT INTO companies (company_name, company_city)
SELECT DISTINCT
    company_name,
    CASE
        WHEN company_name LIKE '%Агро-Експорт%' THEN 'Вінниця'
        WHEN company_name LIKE '%ДТЕК%' THEN 'Дніпро'
        ELSE 'Київ'
    END
FROM clients;

CREATE TABLE client_phones (
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    phone VARCHAR(50) NOT NULL,
    PRIMARY KEY (client_id, phone)
);

INSERT INTO client_phones (client_id, phone)
SELECT id, phone FROM clients;

ALTER TABLE clients
    ADD COLUMN company_id INT REFERENCES companies(id) ON DELETE RESTRICT,
    ADD COLUMN contact_first_name VARCHAR(100),
    ADD COLUMN contact_last_name VARCHAR(100),
    ADD COLUMN contact_position VARCHAR(150) DEFAULT 'Представник клієнта';

UPDATE clients c
SET company_id = co.id,
    contact_last_name = split_part(c.contact_person, ' ', 1),
    contact_first_name = split_part(c.contact_person, ' ', 2)
FROM companies co
WHERE co.company_name = c.company_name;

ALTER TABLE clients
    ALTER COLUMN company_id SET NOT NULL,
    ALTER COLUMN contact_first_name SET NOT NULL,
    ALTER COLUMN contact_last_name SET NOT NULL,
    ALTER COLUMN contact_position SET NOT NULL,
    ADD CONSTRAINT uq_clients_email UNIQUE (email),
    DROP COLUMN company_name,
    DROP COLUMN contact_person,
    DROP COLUMN phone;

-- 3. Виділення довідника категорій product_categories для таблиці products
CREATE TABLE product_categories (
    id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_description VARCHAR(255) NOT NULL
);

INSERT INTO product_categories (category_name, category_description) VALUES
    ('Впровадження', 'Розгортання системи та навчання персоналу'),
    ('Розробка та інтеграції', 'Налаштування зовнішніх сервісів та модулів аналітики'),
    ('Хмара та підтримка', 'Хмарний хостинг та цілодобовий технічний супровід');

ALTER TABLE products
    ADD COLUMN category_id INT REFERENCES product_categories(id) ON DELETE RESTRICT;

UPDATE products
SET category_id = CASE
    WHEN name LIKE '%Інтеграція%' OR name LIKE '%Розробка%' OR name LIKE '%BI-%' THEN 2
    WHEN name LIKE '%хмарну%' OR name LIKE '%підтримки%' THEN 3
    ELSE 1
END;

ALTER TABLE products
    ALTER COLUMN category_id SET NOT NULL;

-- 4. Таблиця deal_products: перехід від сурогатного id до складеного PK (deal_id, product_id)
ALTER TABLE deal_products
    DROP CONSTRAINT uq_deal_product,
    DROP CONSTRAINT deal_products_pkey,
    DROP COLUMN id,
    ADD PRIMARY KEY (deal_id, product_id);

-- 5. Перевірка декомпозиції без втрат (двосторонній EXCEPT повертає 0 рядків)
(
    SELECT c.id, co.company_name, cp.phone, c.email
    FROM clients c
    JOIN companies co ON co.id = c.company_id
    JOIN client_phones cp ON cp.client_id = c.id
    EXCEPT
    SELECT id, company_name, phone, email FROM snap_clients
)
UNION ALL
(
    SELECT id, company_name, phone, email FROM snap_clients
    EXCEPT
    SELECT c.id, co.company_name, cp.phone, c.email
    FROM clients c
    JOIN companies co ON co.id = c.company_id
    JOIN client_phones cp ON cp.client_id = c.id
);
```

---

## 5. Файли лабораторної роботи

* [`1nf.sql`](1nf.sql) та [`erDiagram_1nf.png`](erDiagram_1nf.png) - схема, тестові дані та ER-діаграма після переходу до 1НФ (7 таблиць).
* [`2nf.sql`](2nf.sql) та [`erDiagram_2nf.png`](erDiagram_2nf.png) - схема, тестові дані та ER-діаграма після переходу до 2НФ (8 таблиць).
* [`3nf.sql`](3nf.sql) та [`erDiagram_3nf.png`](erDiagram_3nf.png) - фінальна схема у 3НФ з тестовими даними та ER-діаграмою (10 таблиць).
