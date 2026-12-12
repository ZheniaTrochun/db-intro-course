# Лабораторна робота 5. Нормалізація

**Проєкт:** інтернет-книгарня «Літера»  
**Студент:** вписати ПІБ і групу

Початкова схема — це фізичні таблиці лабораторної 2. Кінцева схема у 3НФ: [01_schema_3nf.sql](01_schema_3nf.sql), дані [02_seed_3nf.sql](02_seed_3nf.sql). Той самий перехід поверх уже заповненої бази: [normalize_from_lab2.sql](normalize_from_lab2.sql). Діаграма після нормалізації: [erd-3nf.png](erd-3nf.png).

Початкова схема **не в 1НФ**, бо `books.author_list` зберігає кілька авторів в одному рядку (`Іван Франко, Леся Українка`).

## Мінімальне покриття функціональних залежностей

Залежності нижче випливають із ключів і з правил магазину, а не просто з випадкового збігу в тестових рядках.

**categories.** `category_id → name, description`. `name → category_id`.

**authors.** `author_id → full_name, birth_year, country`.

**books.** `book_id → isbn, title, category_id, category_name, publication_year, price, stock_qty, page_count, warehouse_code, author_list`. `isbn → book_id`. `category_id → category_name`.

**book_authors.** Нетривіальних залежностей немає: обидва атрибути входять у ключ `(book_id, author_id)`.

**promotions.** `promotion_id → name, book_id, discount_percent`. Знижка не залежить від самої лише книги: у книги може бути кілька різних акцій.

**customers.** `customer_id → full_name, email, phone, city_name, region_name, country_iso, country_name, registered_at`. `email → customer_id`. `country_iso → country_name`. За правилом адресного довідника `country_iso, city_name → region_name`: у межах однієї країни назва міста належить одній області.

**orders.** `order_id → customer_id, customer_name, customer_email, ordered_at, status, shipping_city`. `customer_id → customer_name, customer_email`. Місто доставки від клієнта не залежить.

**order_items.** `order_id, book_id → quantity, unit_price, book_title`. `book_id → book_title`. Ціна позиції від самої лише книги не залежить: це знімок ціни цього замовлення, тож одна й та сама книга в різних замовленнях може мати різну `unit_price`.

**payments.** `payment_id → order_id, amount, method, paid_at`. `order_id → payment_id`, бо `order_id` унікальний.

## Нормальна форма кожної таблиці

| Таблиця | Найвища НФ | Що заважає наступній формі |
|---|---|---|
| categories, authors, book_authors, promotions, payments | BCNF | Кожен детермінант є потенційним ключем |
| books | не 1НФ | `author_list` не атомарний. Навіть якби рядок вважати атомарним, `category_id → category_name` лишає транзитивну залежність |
| order_items | 1НФ, не 2НФ | `book_title` залежить лише від частини ключа `book_id` |
| customers | 2НФ, не 3НФ | Ключ з одного атрибута, часткових залежностей немає. `country_iso → country_name` і `country_iso, city_name → region_name` — залежності неключових атрибутів |
| orders | 2НФ, не 3НФ | `customer_id → customer_name, customer_email`, а `customer_id` не ключ замовлення |

## Аномалії

- Оновлення: зміна назви «Україна» або перейменування області вимагає правити багато рядків клієнтів. Зміна пошти клієнта не оновлює копію в старих замовленнях.
- Вставка: країну не можна додати в довідник, поки немає клієнта з цієї країни. Другого автора не можна додати, не розбираючи рядок `author_list`.
- Видалення: якщо зникне остання клієнтка з Польщі, зникне і факт, що `PL` — це Польща.

## Крок 1. До 1НФ

Прибираємо повторювану групу. Список авторів уже розкладений у `book_authors`, тому нова таблиця не потрібна, достатньо видалити неатомарний стовпець.

`books` після кроку: `book_id, isbn, title, category_id, category_name, publication_year, price, stock_qty, page_count, warehouse_code`.

```sql
ALTER TABLE books DROP COLUMN author_list;
```

## Крок 2. До 2НФ

Єдиний складений ключ із частковою залежністю — у `order_items`. `book_title` залежить від `book_id`, а не від пари `(order_id, book_id)`. Назва вже є в `books.title`.

`order_items` після кроку: `(order_id, book_id) → quantity, unit_price`. Це вже BCNF: `unit_price` лишається, бо залежить від усього ключа.

```sql
ALTER TABLE order_items DROP COLUMN book_title;
```

## Крок 3. До 3НФ

Транзитивні залежності розкладаються так:

- `countries(country_iso, country_name)` з залежності `country_iso → country_name`. Обидва атрибути є потенційними ключами.
- `cities(city_id, city_name, region_name, country_iso)`. Пара `(country_iso, city_name)` унікальна, тому `region_name` залежить від потенційного ключа, а не від неключового атрибута.
- `customers` отримує `city_id` і втрачає `city_name`, `region_name`, `country_iso`, `country_name`.
- `books` втрачає `category_name`: назва лишається в `categories`, де `category_id` і `name` — ключі.
- `orders` втрачає `customer_name` і `customer_email`. Ім’я та пошта визначаються клієнтом.

```sql
ALTER TABLE customers ADD COLUMN city_id INTEGER;
-- city_id заповнюється з нового довідника cities, потім:
ALTER TABLE customers ALTER COLUMN city_id SET NOT NULL;
ALTER TABLE customers DROP COLUMN city_name;
ALTER TABLE customers DROP COLUMN region_name;
ALTER TABLE customers DROP COLUMN country_iso;
ALTER TABLE customers DROP COLUMN country_name;
ALTER TABLE customers
    ADD CONSTRAINT customers_city_id_fkey
    FOREIGN KEY (city_id) REFERENCES cities (city_id);

ALTER TABLE books DROP COLUMN category_name;
ALTER TABLE orders DROP COLUMN customer_name;
ALTER TABLE orders DROP COLUMN customer_email;
```

Повний перехід, разом зі створенням `countries` і `cities` та переносом наявних рядків, лежить у `normalize_from_lab2.sql`. Після нього вісім клієнтів як і раніше з’єднані з містом і країною, сума платежів лишається 5795.00.

## Результат

Кінцеві таблиці: `countries`, `cities`, `categories`, `authors`, `books`, `book_authors`, `promotions`, `customers`, `orders`, `order_items`, `payments`.

У кожній неключовий атрибут залежить від усього ключа і лише від ключа. `isbn`, `email`, `categories.name`, `payments.order_id` і `(country_iso, city_name)` лишаються потенційними ключами, тож схема також у BCNF. Країна автора навмисно лишилась атрибутом `authors.country`: це країна походження людини, а не запис адресного довідника клієнтів, і окремого коду країни для автора вимоги не задають.

![Схема після нормалізації](erd-3nf.png)
