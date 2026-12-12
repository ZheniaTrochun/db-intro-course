# Звіт: лабораторна робота №5 — нормалізація бази даних

**Виконав:** Єремов Дмитро Миколайович, ІМ-51  
**Предметна область:** інтернет-магазин електроніки  
**Формат:** індивідуально

## 1. Мета

Перевірити схему `electronics_store` з лабораторної №2 на надлишковість і аномалії, визначити функціональні залежності (ФЗ) та нормальну форму кожної таблиці, а потім привести схему до 3НФ. Нормалізацію також показано повністю, від ненормалізованого «звіту замовлення» через 1НФ і 2НФ до 3НФ.

Позначення: `X → Y` — X однозначно визначає Y; **PK** — первинний ключ; **CK** — потенційний (кандидатний) ключ; **FK** — зовнішній ключ.

## 2. Бізнес-правила, з яких випливають ФЗ

1. Email однозначно ідентифікує акаунт.
2. Назва категорії унікальна.
3. Пара «бренд + модель» однозначно ідентифікує товар.
4. **Характеристика з однаковою назвою має однаковий тип і одиницю виміру в усьому магазині.** Наприклад, «Оперативна пам’ять» — завжди `number`, `ГБ`, і для смартфонів, і для ноутбуків, і для планшетів.
5. Одна категорія має певний набір характеристик, а товар має одне значення кожної характеристики своєї категорії.
6. Ціна в позиції замовлення фіксується на момент покупки й може відрізнятися від поточної ціни товару. Так, Pixel 9 у замовленні №4 коштував 33 999 грн, а зараз коштує 32 999.
7. Дані отримувача та адреса доставки фіксуються в кожному замовленні окремо: покупець може щоразу вказувати іншого отримувача.

## 3. Аналіз початкової схеми (лабораторна №2)

| Таблиця | Ключі | Функціональні залежності (мінімальний набір) | НФ | Висновок |
|---|---|---|---|---|
| `accounts` | PK `account_id`, CK `email` | `account_id → full_name, email, password_hash, role`; `email → account_id` | BCNF (3НФ) | Без змін |
| `categories` | PK `category_id`, CK `name` | `category_id → name`; `name → category_id` | BCNF | Без змін |
| `products` | PK `product_id`, CK (`brand`, `model`) | `product_id → category_id, name, brand, model, price, stock_quantity`; `brand, model → product_id` | 3НФ формально | Текст `brand` дублюється (Apple — у 2 рядках) → **винесено в довідник `brands`** |
| `characteristics` | PK `characteristic_id`, CK (`category_id`, `name`) | `characteristic_id → category_id, name`; `category_id, name → characteristic_id`; **`name → value_type, unit`** | **1НФ** (порушує 2НФ і 3НФ) | **Декомпозиція: `attributes` + `characteristics`** |
| `product_characteristics` | PK (`product_id`, `characteristic_id`) | `product_id, characteristic_id → value` | BCNF | Без змін |
| `carts` | PK `cart_id`, CK `account_id` | `cart_id → account_id`; `account_id → cart_id` | BCNF | Без змін |
| `cart_items` | PK (`cart_id`, `product_id`) | `cart_id, product_id → quantity` | BCNF | Без змін |
| `customer_orders` | PK `order_id` | `order_id → account_id, created_at, status, payment_method, recipient_name, recipient_phone, delivery_address` | 3НФ | Без змін (див. 3.3) |
| `order_items` | PK (`order_id`, `product_id`) | `order_id, product_id → quantity, unit_price` | 3НФ | Без змін (див. 3.4) |

Найвища нормальна форма початкової схеми загалом — **1НФ**: усі атрибути атомарні, але таблиця `characteristics` не відповідає 2НФ.

### 3.1. Таблиця `characteristics` — порушення 2НФ і 3НФ

Початковий дизайн і дані (фрагмент):

| characteristic_id | category_id | name | value_type | unit |
|---|---|---|---|---|
| 1 | 1 (Смартфони) | Діагональ екрана | number | дюйм |
| 3 | 1 (Смартфони) | Оперативна пам’ять | number | ГБ |
| 5 | 2 (Ноутбуки) | Оперативна пам’ять | number | ГБ |
| 7 | 3 (Планшети) | Діагональ екрана | number | дюйм |
| 9 | 3 (Планшети) | Оперативна пам’ять | number | ГБ |

- **Надлишковість:** пара «тип + одиниця» для «Оперативна пам’ять» записана тричі, для «Діагональ екрана» й «Обсяг пам’яті» — двічі.
- **Порушення 2НФ:** у таблиці є складений потенційний ключ (`category_id`, `name`), а `value_type` і `unit` залежать лише від його частини — `name`. Це часткова залежність.
- **Порушення 3НФ:** `characteristic_id → name → value_type, unit` — неключові атрибути залежать від неключового атрибута `name` (транзитивна залежність).
- **Аномалії:**
  - *оновлення* — щоб змінити одиницю «Оперативна пам’ять», треба оновити 3 рядки; якщо оновити не всі, характеристика матиме різні одиниці в різних категоріях;
  - *вставки* — не можна описати нову характеристику (назву, тип, одиницю), доки її не прив’язано до категорії;
  - *видалення* — якщо видалити останню категорію з характеристикою «Процесор», зникне й інформація про те, що вона текстова.

**Рішення:** виділити довідник `attributes(attribute_id PK, name UQ, value_type, unit)`, а в `characteristics` залишити тільки зв’язок «категорія — характеристика» (`characteristic_id PK, category_id FK, attribute_id FK, UQ(category_id, attribute_id)`). Тепер:
- `attributes`: `attribute_id → name, value_type, unit`, `name → attribute_id` — BCNF;
- `characteristics`: `characteristic_id → category_id, attribute_id`, `category_id, attribute_id → characteristic_id` — BCNF.

`characteristic_id` зберігає значення, тому `product_characteristics` не змінюється.

### 3.2. Таблиця `products` — дублювання бренду

| product_id | name | brand | model |
|---|---|---|---|
| 2 | Смартфон iPhone 16 | Apple | iPhone 16 |
| 5 | Планшет iPad Air | Apple | iPad Air |

Формально таблиця в 3НФ, бо єдиний детермінант, крім PK, — (`brand`, `model`) — теж потенційний ключ. Але бренд зберігається як довільний текст у кожному рядку:
- *аномалія оновлення* — перейменування бренду потребує зміни всіх його товарів; описка («apple» замість «Apple») непомітно створює «новий» бренд;
- *аномалія вставки* — не можна зареєструвати бренд, поки немає жодного його товару.

**Рішення:** довідник `brands(brand_id PK, name UQ)`, у `products` замість `brand` — `brand_id FK`, а правило 3 закріплено обмеженням `UNIQUE (brand_id, model)`.

### 3.3. Чому `customer_orders` не змінювалась

Дані «Олена Савчук, +380671110001, м. Київ, вул. Хрещатик, 10» повторюються в замовленнях №1 і №4. Проте це не транзитивна залежність: `account_id` не визначає отримувача й адресу, бо той самий покупець може оформити доставку іншій людині або на іншу адресу (правило 7). Ці поля описують конкретне замовлення й залежать лише від `order_id`, тож таблиця в 3НФ. Якщо винести їх в окрему таблицю адрес, зміна адреси в профілі «переписала» б історію вже доставлених замовлень.

### 3.4. Чому `order_items.unit_price` — не часткова залежність

Якби ціна позиції визначалася лише `product_id` (частиною складеного ключа), це порушувало б 2НФ. Але згідно з правилом 6 `unit_price` — ціна на момент замовлення, тому `product_id ↛ unit_price`. Дані це підтверджують: Pixel 9 є в замовленнях №3 (32 999) і №4 (33 999). `unit_price` залежить від усього ключа (`order_id`, `product_id`).

## 4. Повна нормалізація від ненормалізованої форми (UNF → 1НФ → 2НФ → 3НФ)

Щоб показати всі етапи, візьмемо дані, як їх бачить менеджер у «звіті замовлення» — одній таблиці, з якої виросла модель.

### 4.0. Ненормалізована форма (UNF)

```
ORDER_REPORT(
  order_id, created_at, status, payment_method,
  account_id, full_name, email, password_hash, role,
  recipient_name, recipient_phone, delivery_address,
  { product_id, product_name, brand, model, category_id, category_name,
    price, stock_quantity, quantity, unit_price,
    { characteristic_name, value_type, unit, value } }
)
```

Фігурні дужки позначають **повторювані групи**: одне замовлення має кілька товарів, а кожен товар — кілька характеристик. Приклад одного рядка «звіту»: замовлення №1 → товари «Galaxy S25 [Діагональ 6.2 дюйм; Пам’ять 256 ГБ; RAM 12 ГБ]» та «iPhone 16 [6.1; 128; 8]». Таблиця не в 1НФ.

**Повний (мінімальний) набір ФЗ вихідного відношення:**

| № | ФЗ |
|---|---|
| F1 | `order_id → created_at, status, payment_method, account_id, recipient_name, recipient_phone, delivery_address` |
| F2 | `account_id → full_name, email, password_hash, role` |
| F3 | `email → account_id` |
| F4 | `product_id → product_name, brand, model, category_id, price, stock_quantity` |
| F5 | `brand, model → product_id` |
| F6 | `category_id → category_name` |
| F7 | `category_name → category_id` |
| F8 | `order_id, product_id → quantity, unit_price` |
| F9 | `characteristic_name → value_type, unit` |
| F10 | `product_id, characteristic_name → value` |

### 4.1. Перехід до 1НФ

Повторювані групи винесено в окремі відношення з ключем «батьківського» рядка, щоб усі значення стали атомарними:

- **ORDERS_1** (`order_id` PK, created_at, status, payment_method, account_id, full_name, email, password_hash, role, recipient_name, recipient_phone, delivery_address)
- **ORDER_LINES_1** (`order_id`, `product_id` — PK, product_name, brand, model, category_id, category_name, price, stock_quantity, quantity, unit_price)
- **PRODUCT_SPECS_1** (`product_id`, `characteristic_name` — PK, category_id, value_type, unit, value)

Тепер у кожній клітинці одне значення, а рядки ідентифікуються ключем. Але залишилися аномалії: дані товару повторюються в кожному замовленні, де він є (Pixel 9 — у №3 і №4); тип і одиниця характеристики дублюються для кожного товару.

### 4.2. Перехід до 2НФ — усунення часткових залежностей

| Відношення | Часткова залежність | Дія |
|---|---|---|
| ORDER_LINES_1 | `product_id → product_name, brand, model, category_id, category_name, price, stock_quantity` (F4, F6) — залежать лише від частини ключа | Винести в **PRODUCTS_2** |
| PRODUCT_SPECS_1 | `characteristic_name → value_type, unit` (F9); `product_id → category_id` (F4) | Винести в **SPEC_DEFS_2**; `category_id` уже є в PRODUCTS_2 |

Результат 2НФ:

- **ORDERS_2** (`order_id` PK, created_at, status, payment_method, account_id, full_name, email, password_hash, role, recipient_name, recipient_phone, delivery_address) — ключ простий, тож 2НФ виконується автоматично
- **PRODUCTS_2** (`product_id` PK, product_name, brand, model, category_id, category_name, price, stock_quantity)
- **ORDER_ITEMS_2** (`order_id`, `product_id` — PK; quantity, unit_price) — F8
- **SPEC_DEFS_2** (`characteristic_name` PK, value_type, unit) — F9
- **PRODUCT_SPECS_2** (`product_id`, `characteristic_name` — PK; value) — F10

### 4.3. Перехід до 3НФ — усунення транзитивних залежностей

| Відношення | Транзитивна залежність | Дія |
|---|---|---|
| ORDERS_2 | `order_id → account_id → full_name, email, password_hash, role` (F1 + F2) | Винести в **accounts** |
| PRODUCTS_2 | `product_id → category_id → category_name` (F4 + F6) | Винести в **categories** |
| PRODUCTS_2 | текст `brand` повторюється в товарах одного бренду | Довідник **brands**, у товарі — `brand_id` |
| SPEC_DEFS_2 / PRODUCT_SPECS_2 | Характеристика допустима лише для товарів певної категорії (правило 5) | Довідник **attributes** + зв’язок «категорія — характеристика» **characteristics**; значення — у **product_characteristics** |

Фінальні відношення 3НФ (збігаються з `schema_3nf.sql`; `carts` і `cart_items` не входили до звіту замовлення й не змінювались):

| Таблиця | PK | FK | Інші атрибути |
|---|---|---|---|
| `accounts` | `account_id` | — | full_name, email (UQ), password_hash, role |
| `categories` | `category_id` | — | name (UQ) |
| `brands` | `brand_id` | — | name (UQ) |
| `products` | `product_id` | `category_id` → categories, `brand_id` → brands | name, model, price, stock_quantity; UQ(brand_id, model) |
| `attributes` | `attribute_id` | — | name (UQ), value_type, unit |
| `characteristics` | `characteristic_id` | `category_id` → categories, `attribute_id` → attributes | UQ(category_id, attribute_id) |
| `product_characteristics` | (`product_id`, `characteristic_id`) | на products і characteristics | value |
| `carts` | `cart_id` | `account_id` → accounts (UQ) | — |
| `cart_items` | (`cart_id`, `product_id`) | на carts і products | quantity |
| `customer_orders` | `order_id` | `account_id` → accounts | created_at, status, payment_method, recipient_name, recipient_phone, delivery_address |
| `order_items` | (`order_id`, `product_id`) | на customer_orders і products | quantity, unit_price |

У кожній таблиці неключові атрибути залежать лише від ключа, повністю і нетранзитивно, тож схема в 3НФ. Усі детермінанти — потенційні ключі, тож схема відповідає й BCNF.

## 5. Зміни існуючих таблиць (`ALTER TABLE`)

Повний скрипт — `migrate_to_3nf.sql`. Він переносить дані без втрат.

**`characteristics`** — до:
```sql
CREATE TABLE characteristics (
    characteristic_id  INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    category_id        INTEGER NOT NULL REFERENCES categories,
    name               VARCHAR(80) NOT NULL,
    value_type         VARCHAR(20) NOT NULL,
    unit               VARCHAR(20),
    CONSTRAINT uq_characteristics_category_name UNIQUE (category_id, name)
);
```
після (нова таблиця + зміна):
```sql
CREATE TABLE attributes (
    attribute_id  INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    name          VARCHAR(80) NOT NULL UNIQUE,
    value_type    VARCHAR(20) NOT NULL CHECK (value_type IN ('text', 'number', 'boolean')),
    unit          VARCHAR(20)
);
INSERT INTO attributes (name, value_type, unit)
SELECT DISTINCT name, value_type, unit FROM characteristics ORDER BY name;

ALTER TABLE characteristics ADD COLUMN attribute_id INTEGER;
UPDATE characteristics c SET attribute_id = a.attribute_id
FROM attributes a WHERE a.name = c.name;

ALTER TABLE characteristics
    ALTER COLUMN attribute_id SET NOT NULL,
    ADD CONSTRAINT fk_characteristics_attribute
        FOREIGN KEY (attribute_id) REFERENCES attributes (attribute_id) ON DELETE RESTRICT,
    DROP CONSTRAINT uq_characteristics_category_name,
    ADD CONSTRAINT uq_characteristics_category_attribute UNIQUE (category_id, attribute_id),
    DROP COLUMN name,
    DROP COLUMN value_type,
    DROP COLUMN unit;
```

**`products`** — до: `brand VARCHAR(80) NOT NULL`; після:
```sql
CREATE TABLE brands (
    brand_id  INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    name      VARCHAR(80) NOT NULL UNIQUE
);
INSERT INTO brands (name) SELECT DISTINCT brand FROM products ORDER BY brand;

ALTER TABLE products ADD COLUMN brand_id INTEGER;
UPDATE products p SET brand_id = b.brand_id FROM brands b WHERE b.name = p.brand;

ALTER TABLE products
    ALTER COLUMN brand_id SET NOT NULL,
    ADD CONSTRAINT fk_products_brand
        FOREIGN KEY (brand_id) REFERENCES brands (brand_id) ON DELETE RESTRICT,
    ADD CONSTRAINT uq_products_brand_model UNIQUE (brand_id, model),
    DROP COLUMN brand;
```

## 6. Оновлена ER-діаграма

![ER-діаграма після нормалізації](model/electronics-er-3nf.png)

Вихідний файл — `model/electronics-er-3nf.dot`, також є SVG. Нові таблиці позначено зеленим, змінені — жовтим.

## 7. Перевірка

Обидва шляхи перевірено в PostgreSQL 16.15 (вивід у `verification.txt`):

1. `schema.sql` (лаба №2) → `migrate_to_3nf.sql` → `verify.sql`;
2. `schema_3nf.sql` (чисте створення) → `verify.sql`.

Результат обох шляхів однаковий: 11 таблиць, 5 характеристик у довіднику `attributes` замість 9 дубльованих описів, 4 бренди. Запит Q5 з лабораторної №4 тепер працює через `JOIN brands`, повертає Apple — 2 товари. Обмеження працюють: вставка неіснуючого бренду (FK), повтор пари бренд+модель (UNIQUE), повтор назви характеристики (UNIQUE) і видалення бренду, що використовується (RESTRICT), відхиляються з помилкою.
