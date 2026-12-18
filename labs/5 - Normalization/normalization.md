# Звіт до Лабораторної роботи №5: Нормалізація бази даних (до 3НФ)

**Виконав:** Кузьменко Артур Олегович, група ІМ-55  
**Предметна область:** Інтернет-магазин електроніки та гаджетів  
**СУБД:** PostgreSQL (інструмент запитів pgAdmin 4)

### Порядок запуску файлів (`labs/5 - Normalization/`)
1. `01_alter_to_3nf.sql` - міграція початкової схеми БД із Лабораторної роботи №2 до 3НФ за допомогою команд `ALTER TABLE` та перенесення існуючих даних.
2. `02_schema_3nf.sql` - повне створення нормалізованої схеми бази даних у 3НФ (`DROP TABLE` + `CREATE TABLE`), заповнення тестовими даними (`INSERT`) та контрольний `SELECT`-запит для перевірки цілісності зв'язків.

---

## 1. Аналіз початкової схеми (ЛР №2) та функціональні залежності

Початкова схема бази даних складалася з 6 таблиць: `categories`, `products`, `customers`, `orders`, `order_items`, `payments`.

### 1.1. Повний набір функціональних залежностей (ФЗ) початкової схеми

* **Таблиця `categories`:**
  * `category_id → name, description`
  * `name → category_id, description` (потенційний ключ `UNIQUE`)
* **Таблиця `products`:**
  * `product_id → category_id, name, price, stock_quantity`
* **Таблиця `customers`:**
  * `customer_id → full_name, email, phone, created_at`
  * `email → customer_id, full_name, phone, created_at` (потенційний ключ `UNIQUE`)
  * *Примітка:* `full_name` є складеним неатомарним атрибутом `{last_name, first_name, middle_name}`.
* **Таблиця `orders`:**
  * `order_id → customer_id, order_date, status, shipping_address`
  * *Примітка:* `shipping_address` є складеним неатомарним атрибутом `{city_name, street, building, apartment}`, при цьому однакова адреса дублюється між різними замовленнями одного покупця.
* **Таблиця `order_items`:**
  * `order_item_id → order_id, product_id, quantity, unit_price`
  * `(order_id, product_id) → order_item_id, quantity, unit_price` (складений унікальний ключ)
* **Таблиця `payments`:**
  * `payment_id → order_id, payment_date, amount, payment_method, status`
  * `order_id → payment_id, payment_date, amount, payment_method, status` (`UNIQUE` зв'язок 1:1)

### 1.2. Оцінка початкової нормальної форми та виявлені аномалії

* **Найвища нормальна форма початкової схеми:** **0НФ / ненормалізована (UNF)** щодо таблиць `customers` та `orders` через наявність неатомарних складених атрибутів (таблиці `categories`, `products`, `order_items`, `payments` уже відповідають вимогам **3НФ**).
* **Виявлені проблеми та аномалії:**
  1. **Порушення 1НФ (неатомарність даних):** у `customers.full_name` ПІБ зберігається одним рядком (`'Кузьменко Артур Олегович'`), а в `orders.shipping_address` одним рядком об'єднано місто, вулицю, будинок і квартиру (`'м. Київ, вул. Хрещатик, 22, кв. 14'`). Це ускладнює пошук, сортування та фільтрацію за окремими компонентами.
  2. **Аномалія оновлення (Update anomaly):** клієнт №1 оформив два замовлення (`order_id = 1` та `order_id = 3`) на одну й ту саму адресу. У разі зміни адреси або перейменування міста доведеться оновлювати кілька записів у таблиці `orders`, що створює ризик розбіжності даних.
  3. **Аномалія вставки (Insertion anomaly):** неможливо зберегти адресу клієнта до оформлення ним першого замовлення (наприклад, для зареєстрованого клієнта №4 `Резніков Нікіта Сергійович`, який ще не має замовлень).
  4. **Аномалія видалення (Deletion anomaly):** при видаленні єдиного замовлення клієнта (наприклад, `order_id = 2` клієнта `Бабенко Ярослав`) повністю втрачається інформація про його адресу доставки.

---

## 2. Покроковий процес нормалізації (1НФ → 2НФ → 3НФ)

### Етап 1. Приведення до Першої нормальної форми (1НФ)

**Критерій 1НФ:** усі атрибути мають бути атомарними (неподільними), без повторюваних груп чи складених текстових полів.

* У таблиці **`customers`** атрибут `full_name` розділено на три атомарні стовпці: `last_name` (прізвище), `first_name` (ім'я) та `middle_name` (по батькові, може бути `NULL`).
* У таблиці **`orders`** атрибут `shipping_address` розділено на атомарні складові: `city_name`, `street`, `building`, `apartment`.

**Проміжна структура змінених таблиць у 1НФ:**
* `customers(customer_id [PK], last_name, first_name, middle_name, email [UK], phone, created_at)`
* `orders(order_id [PK], customer_id [FK], order_date, status, city_name, street, building, apartment)`

*Результат:* усунуто неатомарність атрибутів, проте в таблиці `orders` усе ще дублюється повна адреса доставки при повторних замовленнях одного клієнта.

---

### Етап 2. Приведення до Другої нормальної форми (2НФ)

**Критерій 2НФ:** таблиця перебуває в 1НФ, і жоден неключовий атрибут не залежить від частини складеного ключа (відсутні часткові залежності та надлишкове дублювання груп атрибутів сутності).

* У таблиці **`order_items`** для складеного ключа `(order_id, product_id)` обидва неключові атрибути (`quantity` та `unit_price`) залежать від усього ключа цілком, тому часткових залежностей немає.
* Для усунення дублювання адрес доставки в **`orders`** атрибути адреси винесено в окрему таблицю **`customer_addresses`** (зв'язок `1:N` з `customers`), а в таблиці `orders` залишено лише зовнішній ключ `address_id`.

**Проміжна структура таблиць у 2НФ:**
* `customer_addresses(address_id [PK], customer_id [FK], city_name, street, building, apartment)`
* `orders(order_id [PK], customer_id [FK], address_id [FK], order_date, status)`

*Результат:* кожна адреса клієнта зберігається лише один раз і перевикористовується в усіх його замовленнях; усунуто аномалії вставки та видалення адрес. Проте у `customer_addresses` назва міста `city_name` дублюється між різними адресами.

---

### Етап 3. Приведення до Третьої нормальної форми (3НФ)

**Критерій 3НФ:** таблиця перебуває в 2НФ, і жоден неключовий атрибут не залежить транзитивно від первинного ключа через інший неключовий атрибут.

* У таблиці **`customer_addresses`** назва міста `city_name` є окремою довідковою сутністю: вона повторюється для різних адрес у межах одного міста та не залежить від конкретної вулиці чи квартири.
* Створено окремий довідник міст **`cities`**, а в таблиці `customer_addresses` текстове поле `city_name` замінено на зовнішній ключ `city_id`.

**Фінальна структура нормалізованих таблиць у 3НФ (8 таблиць):**

| № | Таблиця | Первинний ключ (PK) | Зовнішні ключі (FK) | Неключові атрибути | Нормальна форма |
| :--- | :--- | :--- | :--- | :--- | :---: |
| 1 | `categories` | `category_id` | — | `name` (UK), `description` | 3НФ |
| 2 | `products` | `product_id` | `category_id` → `categories` | `name`, `price`, `stock_quantity` | 3НФ |
| 3 | `customers` | `customer_id` | — | `last_name`, `first_name`, `middle_name`, `email` (UK), `phone`, `created_at` | 3НФ |
| 4 | `cities` | `city_id` | — | `city_name` (UK) | 3НФ |
| 5 | `customer_addresses` | `address_id` | `customer_id` → `customers`<br>`city_id` → `cities` | `street`, `building`, `apartment` | 3НФ |
| 6 | `orders` | `order_id` | `customer_id` → `customers`<br>`address_id` → `customer_addresses` | `order_date`, `status` | 3НФ |
| 7 | `order_items` | `order_item_id` | `order_id` → `orders`<br>`product_id` → `products` | `quantity`, `unit_price` | 3НФ |
| 8 | `payments` | `payment_id` | `order_id` → `orders` (UK) | `payment_date`, `amount`, `payment_method`, `status` | 3НФ |

---

## 3. SQL-команди модифікації схеми (`ALTER TABLE`)

Для переведення існуючих таблиць із Лабораторної роботи №2 у 3НФ без втрати даних використано такі команди модифікації (повний скрипт міститься у файлі `01_alter_to_3nf.sql`):

```sql
-- 1. Приведення таблиці customers до 1НФ (розділення full_name на атомарні атрибути)
ALTER TABLE customers
    ADD COLUMN last_name   VARCHAR(50),
    ADD COLUMN first_name  VARCHAR(50),
    ADD COLUMN middle_name VARCHAR(50);

UPDATE customers
SET last_name   = SPLIT_PART(full_name, ' ', 1),
    first_name  = SPLIT_PART(full_name, ' ', 2),
    middle_name = NULLIF(SPLIT_PART(full_name, ' ', 3), '');

ALTER TABLE customers
    ALTER COLUMN last_name SET NOT NULL,
    ALTER COLUMN first_name SET NOT NULL,
    DROP COLUMN full_name;

-- 2. Оновлення таблиці orders: прив'язка до нормалізованої таблиці customer_addresses
ALTER TABLE orders
    ADD COLUMN address_id INTEGER REFERENCES customer_addresses(address_id) ON DELETE RESTRICT;

ALTER TABLE orders
    ALTER COLUMN address_id SET NOT NULL,
    DROP COLUMN shipping_address;
```

Повний DDL-скрипт створення всіх 8 таблиць у 3НФ з обмеженнями `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK` та тестовими даними наведено у файлі `02_schema_3nf.sql`.

---

## 4. Оновлена ER-діаграма та перевірка в pgAdmin 4

### 4.1. Оновлена ER-діаграма бази даних (3НФ)
![Оновлена ER-діаграма у 3НФ](er_diagram_3nf.png)

### 4.2. Результати виконання скриптів у pgAdmin 4
Виконання скрипту міграції `01_alter_to_3nf.sql`:
![Виконання міграції ALTER TABLE](alter_to_3nf.png)

Виконання повної схеми у 3НФ (`02_schema_3nf.sql`) та перевірка об'єднання таблиць (`orders`, `customers`, `customer_addresses`, `cities`):
![Перевірка нормалізованої схеми у 3НФ](normalization_3nf.png)

---

## 5. Висновки

У ході виконання лабораторної роботи №5 я проаналізовав початкову схему бази даних інтернет-магазину, визначив мінімальний набір функціональних залежностей та виявив порушення 1НФ і надлишковість даних у таблицях `customers` та `orders`. Поетапна декомпозиція (1НФ → 2НФ → 3НФ) дозволила мені виділити окремі сутності `customer_addresses` та `cities`, усунути дублювання ПІБ й адрес доставки та запобігти аномаліям вставки, оновлення і видалення. Роботу нової схеми я підтвердив виконанням DDL/DML-скриптів у pgAdmin 4 та оновленою ER-діаграмою.