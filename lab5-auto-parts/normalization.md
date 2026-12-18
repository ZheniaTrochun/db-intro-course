# Лабораторна робота №5 — Нормалізація бази даних

**Виконав:** Биченко Роман В'ячеславович, ІМ-54

**Предметна область:** інтернет-магазин автозапчастин.

## 1. Мета та початкова схема

Мета роботи — перевірити функціональні залежності та нормальні форми таблиць, показати аномалії надлишкового зберігання інформації та виконати декомпозицію до 3NF.

За основу взято `schema.sql` та `data.sql` лабораторної №2 ([PR #339](https://github.com/ZheniaTrochun/db-intro-course/pull/339)). Початкові сім таблиць у схемі `public` містять 46 записів. За прийнятими бізнес-правилами вони вже відповідають 3NF. Тому для демонстрації створено окремий денормалізований приклад `norm_demo`, а результат декомпозиції завантажено у `norm_final`. Початкові таблиці не змінюються.

## 2. Функціональні залежності початкових таблиць

Стрілка `X -> Y` означає, що значення X однозначно визначає Y. Нижче праві частини згруповані для читабельності; їх можна розбити на окремі залежності з одним атрибутом справа. Перелічені залежності випливають із ключів та прийнятих бізнес-правил, а не лише зі збігів у тестових даних.

| Таблиця | Кандидатні ключі | Функціональні залежності |
|---|---|---|
| customers | customer_id; email | customer_id -> first_name, last_name, email, phone, created_at; email -> customer_id |
| categories | category_id | category_id -> name, description |
| suppliers | supplier_id | supplier_id -> name, email, phone |
| products | product_id; sku | product_id -> category_id, supplier_id, name, sku, description, price, stock_quantity; sku -> product_id |
| orders | order_id | order_id -> customer_id, order_date, status |
| order_items | order_item_id; (order_id, product_id) | order_item_id -> order_id, product_id, quantity, unit_price; (order_id, product_id) -> order_item_id |
| payments | payment_id | payment_id -> order_id, amount, payment_date, method, status |

Залежності для альтернативних ключів випливають транзитивно з наведеного набору. Унікальність назви категорії, телефону, електронної пошти постачальника тощо не припускається. `order_id` не є ключем таблиці payments: замовлення може мати кілька спроб оплати.

## 3. Перевірка нормальних форм початкових таблиць

| Таблиця | 1NF | 2NF | 3NF | Пояснення |
|---|---|---|---|---|
| customers | Так | Так | Так | Атомарні поля; обидва ключі прості; дані покупця не залежать від неключового атрибута |
| categories | Так | Так | Так | Опис та назва визначаються category_id |
| suppliers | Так | Так | Так | Контакти визначаються supplier_id |
| products | Так | Так | Так | Дані товару залежать від ключа; назви категорій і контакти постачальників зберігаються окремо |
| orders | Так | Так | Так | Відомості про покупця винесені в customers |
| order_items | Так | Так | Так | quantity та unit_price залежать від усієї пари order_id, product_id; окремо жоден із них не визначає ці поля |
| payments | Так | Так | Так | Сума, дата, метод та статус визначаються payment_id |

Усі таблиці мають атомарні значення в межах обраної моделі. За наведеним набором ФЗ детермінанти всіх нетривіальних залежностей є суперключами, тому виконується також BCNF; для цієї роботи достатньо обґрунтування 3NF. Інші бізнес-правила можуть змінити набір залежностей.

Поточна ціна `products.price` і історична ціна `order_items.unit_price` — різні факти, тому їх окреме зберігання не є надлишковістю. Загальна вартість замовлення розраховується як сума quantity * unit_price.

## 4. Ненормалізований приклад (UNF)

У `denormalized.sql` створено представлення `norm_demo.source_flat`, яке об'єднує шість таблиць із даними про замовлення. З нього створено таблицю `orders_unf`:

- PK: order_id.
- Атрибути: order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, items.
- `items` — JSONB-масив із позиціями замовлення та даними товарів, категорій, постачальників. У межах цієї навчальної моделі масив є повторюваною групою, тому таблицю розглядаємо як UNF.

Залежність на рівні замовлення: order_id -> customer_id, order_date, status, items; customer_id -> first_name, last_name, email, phone, created_at; email -> customer_id. Залежності всередині групи items деталізовано після розгортання нижче.

Отримано п'ять замовлень, кожне з двома позиціями. Окремо збережено `extra_customers`, `extra_products`, `extra_categories`, `extra_suppliers` та `payment_source`, щоб не втратити дані, відсутні в INNER JOIN (один покупець без замовлень, один товар без замовлень, 6 оплат; додаткових категорій і постачальників у цьому наборі немає).

```sql
ALTER TABLE norm_demo.orders_unf ADD PRIMARY KEY (order_id);
ALTER TABLE norm_demo.orders_unf ALTER COLUMN items SET NOT NULL;
```

![UNF](screenshots/01-denormalized.png)

## 5. Перехід до 1NF

У `anomalies.sql` використано `jsonb_to_recordset`, який перетворює кожен елемент масиву на окремий рядок. Результат — `norm_demo.orders_1nf`, 10 рядків.

Атрибути: order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at, order_item_id, product_id, quantity, unit_price, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone.

Кандидатні ключі: (order_id, product_id), order_item_id. Оскільки sku визначає product_id, (order_id, sku) також є кандидатним ключем за бізнес-правилами; його окремо не реалізовано в демонстраційній таблиці.

Мінімальний набір ФЗ (згруповані праві частини):

- order_id -> customer_id, order_date, status
- customer_id -> first_name, last_name, email, phone, created_at
- email -> customer_id
- product_id -> category_id, supplier_id, product_name, sku, product_description, price, stock_quantity
- sku -> product_id
- category_id -> category_name, category_description
- supplier_id -> supplier_name, supplier_email, supplier_phone
- (order_id, product_id) -> order_item_id, quantity, unit_price
- order_item_id -> order_id, product_id

Кожен рядок містить одну позицію. Однак `order_id` та `product_id` окремо визначають неключові атрибути, тобто є часткові залежності від складеного кандидатного ключа. Отже, найвища форма цієї таблиці — 1NF.

```sql
ALTER TABLE norm_demo.orders_1nf ADD PRIMARY KEY (order_id, product_id);
ALTER TABLE norm_demo.orders_1nf ALTER COLUMN order_item_id SET NOT NULL;
ALTER TABLE norm_demo.orders_1nf ADD UNIQUE (order_item_id);
```

### Аномалії

| Аномалія | Дія | Фактичний результат |
|---|---|---|
| INSERT | Додавання покупця №999 без замовлення | Помилка NOT NULL, 0 доданих рядків |
| UPDATE | Зміна телефону покупця №1 в одній позиції | 2 різні номери замість одного |
| DELETE | Видалення єдиного замовлення покупця №2 | 2 рядки до видалення, 0 після |

Демонстрації виконано в окремих транзакціях з ROLLBACK. Після скасування відновлено 10 рядків.

![Аномалії](screenshots/02-anomalies.png)

## 6. Перехід до 2NF

У `normalization.sql` розділено дані замовлень, товарів і позицій. Це прибирає часткові залежності.

| Таблиця | Атрибути | Ключі | Записів |
|---|---|---|---:|
| orders_2nf | order_id, customer_id, order_date, status, first_name, last_name, email, phone, created_at | PK order_id | 5 |
| products_2nf | product_id, category_id, supplier_id, product_name, sku, product_description, price, stock_quantity, category_name, category_description, supplier_name, supplier_email, supplier_phone | PK product_id; UQ sku | 9 |
| items_2nf | order_item_id, order_id, product_id, quantity, unit_price | PK order_item_id; UQ (order_id, product_id); FK order_id, product_id | 10 |

```sql
ALTER TABLE norm_demo.orders_2nf ADD PRIMARY KEY (order_id);
ALTER TABLE norm_demo.products_2nf ADD PRIMARY KEY (product_id);
ALTER TABLE norm_demo.products_2nf ALTER COLUMN sku SET NOT NULL;
ALTER TABLE norm_demo.products_2nf ADD UNIQUE (sku);
ALTER TABLE norm_demo.items_2nf ADD PRIMARY KEY (order_item_id);
ALTER TABLE norm_demo.items_2nf ALTER COLUMN order_id SET NOT NULL;
ALTER TABLE norm_demo.items_2nf ALTER COLUMN product_id SET NOT NULL;
ALTER TABLE norm_demo.items_2nf ADD UNIQUE (order_id, product_id);
ALTER TABLE norm_demo.items_2nf ADD FOREIGN KEY (order_id) REFERENCES norm_demo.orders_2nf(order_id);
ALTER TABLE norm_demo.items_2nf ADD FOREIGN KEY (product_id) REFERENCES norm_demo.products_2nf(product_id);
```

`items_2nf` вже у 3NF за визначеними залежностями. `orders_2nf` та `products_2nf` ще містять транзитивні залежності: order_id -> customer_id -> контакти покупця; product_id -> category_id -> назва та опис категорії; product_id -> supplier_id -> дані постачальника. Тому ці дві таблиці мають найвищу форму 2NF.

## 7. Перехід до 3NF

У `normalization.sql` створено п'ять представлень `customers_3nf`, `categories_3nf`, `suppliers_3nf`, `products_3nf`, `orders_3nf`, які виділяють потрібні атрибути й повертають незалежні записи. Позиції `items_2nf` та окремі оплати `payment_source` вже мають потрібну структуру.

![Результат декомпозиції](screenshots/03-normalization.png)

У `schema.sql` створено фінальні фізичні таблиці в `norm_final`, а `data.sql` переносить дані з проміжних таблиць і представлень. DDL визначає всі ключі, типи й обмеження; змінювати `public` через ALTER TABLE не потрібно, оскільки її дизайн уже нормалізований. Команди ALTER TABLE для створених проміжних таблиць наведено в розділах 4–6.

| Таблиця | Атрибути (PK, FK, UQ позначені) | Записів |
|---|---|---:|
| customers | customer_id (PK), first_name, last_name, email (UQ), phone, created_at | 5 |
| categories | category_id (PK), name, description | 5 |
| suppliers | supplier_id (PK), name, email, phone | 5 |
| products | product_id (PK), category_id (FK), supplier_id (FK), name, sku (UQ), description, price, stock_quantity | 10 |
| orders | order_id (PK), customer_id (FK), order_date, status | 5 |
| order_items | order_item_id (PK), order_id (FK), product_id (FK), quantity, unit_price; UQ (order_id, product_id) | 10 |
| payments | payment_id (PK), order_id (FK), amount, payment_date, method, status | 6 |

ФЗ фінальних таблиць збігаються з розділом 2. Дані покупця, категорії та постачальника зберігаються один раз. Оновлення контактів більше не вимагає змінювати позиції замовлень. Клієнта можна додати без замовлення, а видалення замовлення не видаляє клієнта. Зовнішні ключі захищають пов'язані дані. Правило про наявність хоча б однієї позиції в замовленні не забезпечується самим FK; воно перевіряється на тестових даних та забезпечується логікою оформлення замовлення.

![Створення схеми](screenshots/04-schema.png)

![Перенесення даних](screenshots/05-data.png)

### Оновлена ER-діаграма

![ER-діаграма 3NF](diagrams/er-diagram.png)

[Редагований файл](diagrams/er-diagram.drawio). Зв'язки відповідають фізичній схемі; мінімальна кількість позицій у замовленні на рівні DDL може бути 0, хоча бізнес-правило вимагає щонайменше одну.

## 8. Тестування та перевірка відсутності втрат

Запуск виконано локально у PostgreSQL через psql. У `tests.sql` порівнюються записи в обох напрямках через EXCEPT ALL; також перевірено відновлення плоских даних через JOIN. Це підтверджує відсутність втрат для нашого набору; загальне обґрунтування декомпозиції ґрунтується на ФЗ та ключах спільних атрибутів (order_id, product_id, customer_id, category_id, supplier_id).

| Тести | Результат |
|---|---|
| 1–7: повний збіг усіх семи таблиць | 7/7 PASS |
| 8–11: UNF, 1NF, 2NF та відновлення через JOIN | 4/4 PASS |
| 12–13: незалежні покупець і товар | 2/2 PASS |
| 14–17: історична ціна, оплати, залишки та позиції | 4/4 PASS |
| 18–21: PK, FK, CHECK, UNIQUE | 4/4 PASS |
| Разом | 21/21 PASS |

Початково та після нормалізації — 46 записів; успішні оплати — 8350 грн; історична ціна фільтра — 400 грн, поточна — 500 грн. Тестові зміни скасовано через ROLLBACK. Значення identity-послідовностей можуть збільшитися при тестах навіть після ROLLBACK, що не змінює записи таблиць.

![Результат тестів](screenshots/06-tests.png)

## 9. Висновок

Під час роботи я розглянув структуру бази інтернет-магазину та визначив залежності між атрибутами. На окремому прикладі показано проблеми плоскої таблиці та перехід від UNF до 3NF. Після декомпозиції збережено всі 46 початкових записів, а 21 перевірка пройшла успішно. Початкова база вже була в 3NF за визначеними правилами, тому фінальна схема зберегла її структуру.

Для підготовки SQL-коду, діаграми та документації використано допомогу ШІ. Локальний запуск та скриншоти виконано студентом.
