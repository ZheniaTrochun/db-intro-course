# Лабораторна робота №5
# EasyRail (Нормалізація)

## Мета роботи
Проаналізувати початкову схему бази даних `EasyRail`, знайти надлишковість і аномалії даних, описати функціональні залежності та провести декомпозицію таблиць до третьої нормальної форми (3НФ). Перевірити кінцеві первинні та зовнішні ключі, обмеження цілісності й оновлену ER-діаграму.

---

## Файли роботи

- Завдання лабораторної роботи: [lab_5.md](lab_5.md)
- Початкова ER-діаграма (зображення): [er_initial.png](er_initial.png)
- Початкова ER-модель: [model.mmd](../2%20-%20DDL/model.mmd)
- Виділення днів курсування: [09_route_days_table.sql](09_route_days_table.sql)
- Нормалізація замовлень і сегментів квитка: [10_ticket_segment_tables.sql](10_ticket_segment_tables.sql)
- Видалення похідного поля місткості: [11_carriage_type_cleanup.sql](11_carriage_type_cleanup.sql)
- Фінальна схема у 3НФ: [final_schema_3nf.sql](final_schema_3nf.sql)
- Фінальна ER-діаграма (зображення): [er_3nf.png](er_3nf.png)
- Фінальна ER-модель: [ER_3NF.mmd](ER_3NF.mmd)

---

## 1. Початкова схема та функціональні залежності

![Початкова ER-діаграма](er_initial.png)

### Таблиці початкової схеми

* **stations** (**station_id**, station_name, city)
* **users** (**user_id**, user_name, hashed_password, email, user_role)
* **passengers** (**passenger_id**, *user_id*, passenger_lastname, passenger_name)
* **carriage_type_list** (**carriage_type_id**, carriage_type, carriage_type_price_multiplier, number_of_seats)
* **routes** (**route_id**, route_name, base_segment_price, route_number, route_status, schedule_rule, train_type)
* **carriages** (**carriage_id**, *carriage_type_id*, *route_id*, carriage_number)
* **seat_templates_list** (**seat_id**, *carriage_type_id*, seat_number, is_side, tier_type)
* **trips** (**trip_id**, *route_id*, departure_time, trip_status, delay_minutes)
* **stops** (**stop_id**, *route_id*, *station_id*, arrival_offset_minutes, departure_offset_minutes, stop_order)
* **ticket_segment** (**ticket_id**, *user_id*, *passenger_id*, *trip_id*, *seat_id*, *carriage_id*, *from_station_id*, *to_station_id*, from_stop_order, to_stop_order, ticket_status, created_at, hold_expires_at, paid_at, cancelled_at, price, payment_transaction_id, pdf_url, passenger_lastname, passenger_name, from_station_name, to_station_name, departure_time, arrival_time, boarded_at)
* **refunds** (**refund_id**, *ticket_id*, amount, reason, refund_status, created_at)
* **system_logs** (**log_id**, *user_id*, action, metadata, created_at)

### Функціональні залежності (мінімальний набір)

**Базові залежності від первинних та потенційних ключів:**

* **stations:**
  * `station_id` $\rightarrow$ `station_name, city`
  * `(station_name, city)` $\rightarrow$ `station_id`
* **users:**
  * `user_id` $\rightarrow$ `user_name, hashed_password, email, user_role`
  * `email` $\rightarrow$ `user_id`
* **passengers:**
  * `passenger_id` $\rightarrow$ `user_id, passenger_lastname, passenger_name`
* **carriage_type_list:**
  * `carriage_type_id` $\rightarrow$ `carriage_type, carriage_type_price_multiplier, number_of_seats`
  * `carriage_type` $\rightarrow$ `carriage_type_id`
* **routes:**
  * `route_id` $\rightarrow$ `route_name, base_segment_price, route_number, route_status, schedule_rule, train_type`
  * `route_number` $\rightarrow$ `route_id`
* **carriages:**
  * `carriage_id` $\rightarrow$ `carriage_type_id, route_id, carriage_number`
  * `(route_id, carriage_number)` $\rightarrow$ `carriage_id`
* **seat_templates_list:**
  * `seat_id` $\rightarrow$ `carriage_type_id, seat_number, is_side, tier_type`
  * `(carriage_type_id, seat_number)` $\rightarrow$ `seat_id`
* **trips:**
  * `trip_id` $\rightarrow$ `route_id, departure_time, trip_status, delay_minutes`
  * `(route_id, departure_time)` $\rightarrow$ `trip_id`
* **stops:**
  * `stop_id` $\rightarrow$ `route_id, station_id, arrival_offset_minutes, departure_offset_minutes, stop_order`
  * `(route_id, stop_order)` $\rightarrow$ `stop_id`
  * `(route_id, station_id)` $\rightarrow$ `stop_id`
* **ticket_segment:**
  * `ticket_id` $\rightarrow$ `user_id, passenger_id, trip_id, seat_id, carriage_id, from_station_id, to_station_id, from_stop_order, to_stop_order, ticket_status, created_at, hold_expires_at, paid_at, cancelled_at, price, payment_transaction_id, pdf_url, passenger_lastname, passenger_name, from_station_name, to_station_name, departure_time, arrival_time, boarded_at`
* **refunds:**
  * `refund_id` $\rightarrow$ `ticket_id, amount, reason, refund_status, created_at`
  * `ticket_id` $\rightarrow$ `refund_id`
* **system_logs:**
  * `log_id` $\rightarrow$ `user_id, action, metadata, created_at`

**Додаткові (транзитивні та надлишкові) залежності:**

* `passenger_id` $\rightarrow$ `user_id` *(у `ticket_segment` через `passengers`, якщо квиток купується лише на збережених пасажирів власника профілю)*
* `(trip_id, from_station_id)` $\rightarrow$ `from_stop_order` *(у `ticket_segment` транзитивно через `trips.route_id` та `stops(route_id, station_id)`)*
* `(trip_id, to_station_id)` $\rightarrow$ `to_stop_order` *(у `ticket_segment` транзитивно через `trips.route_id` та `stops(route_id, station_id)`)*
* `passenger_id` $\rightarrow$ `passenger_lastname, passenger_name` *(на момент покупки фіксується як snapshot, але дублює атрибути сутності `passengers`)*
* `from_station_id` $\rightarrow$ `from_station_name`, `to_station_id` $\rightarrow$ `to_station_name` *(на момент покупки фіксується як snapshot, але дублює атрибути `stations`)*
* `(trip_id, from_station_id)` $\rightarrow$ `departure_time`, `(trip_id, to_station_id)` $\rightarrow$ `arrival_time` *(розрахунковий час сегмента поїздки на момент оформлення)*
* `carriage_type_id` $\rightarrow$ `number_of_seats` *(похідний агрегат `COUNT(seat_templates_list.seat_id)` — міжтаблична надлишковість)*

---

## 2. Аналіз початкової нормальної форми

* **Поточна найвища нормальна форма:** **неповна 1NF** (семантичне порушення атомарності у `routes.schedule_rule`), а для решти таблиць — **2NF** (через транзитивні залежності та змішування сутностей у `ticket_segment`).

### Порушення 1NF

1. **Багатозначний домен `routes.schedule_rule`:**
   Хоча фізично стовпець має скалярний тип `ENUM`, семантично він зберігає неатомарні множини днів: поряд з одиничними днями (`MONDAY`..`SUNDAY`) містить агреговані групи (`DAILY`, `WEEKDAYS`, `WEEKENDS`). Через це неможливо описати довільний графік (наприклад, Пн/Ср/Пт) без зміни `ENUM` або дублювання маршруту.

### Відповідність 2NF (після усунення проблеми 1NF)

* Усі таблиці початкової схеми мають прості сурогатні первинні ключі (`UUID`), тому **часткові залежності відсутні** — жоден неключовий атрибут не може залежати від частини первинного ключа.

### Порушення 3NF та інші аномалії

1. **Змішування сутностей «Замовлення/Оплата» та «Сегмент квитка» у `ticket_segment`:**
   Атрибути платіжної сесії (`user_id`, `created_at`, `hold_expires_at`, `paid_at`, `payment_transaction_id`) зберігаються разом з атрибутами конкретного місця (`seat_id`, `carriage_id`, `passenger_id`, `from_station_id`, `to_station_id`, `boarded_at`). Через унікальність `payment_transaction_id` неможливо оплатити кілька квитків одним замовленням без дублювання полів сесії та порушення цілісності.
2. **Транзитивні залежності маршрутних зупинок у `ticket_segment`:**
   У таблиці одночасно зберігаються `trip_id`, `from_station_id`, `to_station_id` та `from_stop_order`, `to_stop_order`. Оскільки `trip_id` визначає `route_id`, пара `(route_id, station_id)` у таблиці `stops` уже однозначно визначає `stop_id` і `stop_order`. Зберігання обох пар створює ризик розсинхронізації (аномалія оновлення).
3. **Транзитивні / дубльовані атрибути зліпка (`snapshot`) у `ticket_segment`:**
   Атрибути `passenger_lastname`, `passenger_name`, `from_station_name`, `to_station_name`, `departure_time`, `arrival_time` транзитивно виводяться з `passenger_id`, `from_station_id`, `to_station_id` та `trip_id` на момент купівлі квитка.
4. **Похідний атрибут `carriage_type_list.number_of_seats`:**
   Атрибут дублює кількість рядків у `seat_templates_list` для відповідного `carriage_type_id`. Додавання чи видалення шаблону місця без оновлення `number_of_seats` призводить до аномалії оновлення.

---

## 3. Етапи нормалізації

### Перехід до 1NF

**Що зроблено:**
* З таблиці `routes` видалено атрибут `schedule_rule`, що містив множини днів.
* Створено таблицю зв'язку `route_days` зі складеним первинним ключем `(route_id, day_of_week)`, де кожен рядок зберігає рівно один атомарний день тижня курсування маршруту.

```sql
CREATE TYPE day_of_week AS ENUM (
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'
);

ALTER TABLE routes
    DROP COLUMN schedule_rule;

CREATE TABLE IF NOT EXISTS route_days (
    route_id UUID NOT NULL,
    day_of_week day_of_week NOT NULL,

    PRIMARY KEY (route_id, day_of_week),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE
);
```

**Таблиці на етапі 1NF:**
* **routes** (**route_id**, route_name, base_segment_price, route_number, route_status, train_type)
* **route_days** (**route_id** *(FK)*, **day_of_week**)
* *(інші таблиці — без змін)*

---

### Перехід до 2NF

Після виділення `route_days` єдиною таблицею зі складеним первинним ключем є `route_days (route_id, day_of_week)`. Оскільки вона не містить жодних неключових атрибутів, а всі інші таблиці мають прості первинні ключі (`UUID`), **часткові залежності повністю відсутні** — схема на цьому етапі вже відповідає **2NF** і додаткової декомпозиції не потребує.

---

### Перехід до 3NF

**Що зроблено:**

1. **Видалено похідний атрибут `number_of_seats` з `carriage_type_list`:**
   Кількість місць у типі вагона тепер однозначно обчислюється за довідником `seat_templates_list` через `COUNT(*)`, що усуває аномалію оновлення.

```sql
ALTER TABLE carriage_type_list
    DROP COLUMN IF EXISTS number_of_seats;
```

2. **Винесено сутність замовлення та оплати в окрему таблицю `orders`:**
   У `orders` перенесено атрибути платіжної сесії (`user_id`, `total_price`, `payment_transaction_id`, `created_at`, `hold_expires_at`, `paid_at`). У `ticket_segment` додано зовнішній ключ `order_id`. Це дозволяє оформлювати кілька квитків в одному замовленні без дублювання даних транзакції.

3. **Усунуто транзитивну залежність `(from_station_id, from_stop_order)` та `(to_station_id, to_stop_order)` у `ticket_segment`:**
   Замість чотирьох надлишкових стовпців уведено прямі посилання `from_stop_id` та `to_stop_id` на `stops(stop_id)`. Порядок зупинок (`stop_order`) і станція (`station_id`) однозначно визначаються через `stops`.

4. **Ізольовано зліпок документа в таблицю `ticket_snapshot` (обґрунтована контрольована денормалізація):**
   Для виконання вимоги бізнес-логіки щодо юридичної незмінності електронного квитка (ADR 003: перейменування станції, зміна ПІБ у профілі або зміна розкладу не повинні змінювати вже виданий PDF-квиток) поля зліпка винесено в окрему таблицю `ticket_snapshot` зі зв'язком `1:1` до `ticket_segment`.
   * *Причина збереження:* ці значення описують історичний факт на момент оформлення квитка і після оплати **не залежать** від поточних значень у `passengers`, `stations` чи `stops`. Винесення в `ticket_snapshot` зберігає 3NF для операційного ядра `ticket_segment`.

```sql
CREATE TABLE IF NOT EXISTS orders (
    order_id UUID DEFAULT uuidv7(),
    user_id UUID NOT NULL,
    total_price INT NOT NULL CHECK (total_price > 0),
    payment_transaction_id TEXT UNIQUE DEFAULT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    hold_expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '10 minutes'),
    paid_at TIMESTAMPTZ NULL DEFAULT NULL,

    PRIMARY KEY (order_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE RESTRICT
);

ALTER TABLE ticket_segment
    DROP CONSTRAINT IF EXISTS chk_ticket_stop_order,
    DROP CONSTRAINT IF EXISTS chk_ticket_times,
    DROP CONSTRAINT IF EXISTS chk_ticket_stations,
    DROP COLUMN IF EXISTS user_id,
    DROP COLUMN IF EXISTS from_station_id,
    DROP COLUMN IF EXISTS to_station_id,
    DROP COLUMN IF EXISTS from_stop_order,
    DROP COLUMN IF EXISTS to_stop_order,
    DROP COLUMN IF EXISTS created_at,
    DROP COLUMN IF EXISTS hold_expires_at,
    DROP COLUMN IF EXISTS paid_at,
    DROP COLUMN IF EXISTS payment_transaction_id,
    DROP COLUMN IF EXISTS passenger_lastname,
    DROP COLUMN IF EXISTS passenger_name,
    DROP COLUMN IF EXISTS from_station_name,
    DROP COLUMN IF EXISTS to_station_name,
    DROP COLUMN IF EXISTS departure_time,
    DROP COLUMN IF EXISTS arrival_time,
    ADD COLUMN order_id UUID NOT NULL,
    ADD COLUMN from_stop_id UUID NOT NULL,
    ADD COLUMN to_stop_id UUID NOT NULL,
    ADD CONSTRAINT chk_ticket_stops CHECK (from_stop_id <> to_stop_id),
    ADD CONSTRAINT fk_ticket_segment_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_ticket_segment_from_stop
        FOREIGN KEY (from_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_ticket_segment_to_stop
        FOREIGN KEY (to_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT;

CREATE TABLE IF NOT EXISTS ticket_snapshot (
    ticket_id UUID NOT NULL,
    passenger_lastname VARCHAR(50) NOT NULL,
    passenger_name VARCHAR(50) NOT NULL,
    from_station_name VARCHAR(100) NOT NULL,
    to_station_name VARCHAR(100) NOT NULL,
    departure_time TIMESTAMPTZ NOT NULL,
    arrival_time TIMESTAMPTZ NOT NULL,

    CONSTRAINT chk_snapshot_times CHECK (arrival_time > departure_time),
    PRIMARY KEY (ticket_id),
    FOREIGN KEY (ticket_id) REFERENCES ticket_segment (ticket_id) ON DELETE CASCADE
);
```

**Фінальна структура таблиць у 3NF:**

* **stations** (**station_id**, station_name, city)
* **users** (**user_id**, user_name, hashed_password, email, user_role)
* **passengers** (**passenger_id**, *user_id*, passenger_lastname, passenger_name)
* **carriage_type_list** (**carriage_type_id**, carriage_type, carriage_type_price_multiplier)
* **routes** (**route_id**, route_name, base_segment_price, route_number, route_status, train_type)
* **route_days** (**route_id** *(FK)*, **day_of_week**)
* **carriages** (**carriage_id**, *carriage_type_id*, *route_id*, carriage_number)
* **seat_templates_list** (**seat_id**, *carriage_type_id*, seat_number, is_side, tier_type)
* **trips** (**trip_id**, *route_id*, departure_time, trip_status, delay_minutes)
* **stops** (**stop_id**, *route_id*, *station_id*, arrival_offset_minutes, departure_offset_minutes, stop_order)
* **orders** (**order_id**, *user_id*, total_price, payment_transaction_id, created_at, hold_expires_at, paid_at)
* **ticket_segment** (**ticket_id**, *order_id*, *passenger_id*, *trip_id*, *carriage_id*, *seat_id*, *from_stop_id*, *to_stop_id*, ticket_status, price, cancelled_at, boarded_at, pdf_url)
* **ticket_snapshot** (**ticket_id** *(FK)*, passenger_lastname, passenger_name, from_station_name, to_station_name, departure_time, arrival_time)
* **refunds** (**refund_id**, *ticket_id*, amount, reason, refund_status, created_at)
* **system_logs** (**log_id**, *user_id*, action, metadata, created_at)

---

## 4. Фінальна схема

![Оновлена ER-діаграма у 3NF](er_3nf.png)

---

## 5. SQL

Повний виконуваний DDL-файл фінальної нормалізованої схеми:
[final_schema_3nf.sql](final_schema_3nf.sql).

Покрокові зміни нормалізації представлені окремими скриптами:
[09_route_days_table.sql](09_route_days_table.sql),
[10_ticket_segment_tables.sql](10_ticket_segment_tables.sql),
[11_carriage_type_cleanup.sql](11_carriage_type_cleanup.sql).

```sql
DROP TABLE IF EXISTS
    system_logs,
    refunds,
    ticket_snapshot,
    ticket_segment,
    orders,
    stops,
    trips,
    seat_templates_list,
    carriages,
    route_days,
    routes,
    carriage_type_list,
    passengers,
    users,
    stations
CASCADE;

DROP TYPE IF EXISTS
    refund_status,
    user_role,
    ticket_status,
    trip_status,
    tier_type,
    train_type,
    day_of_week,
    schedule_rule,
    route_status,
    carriage_type
CASCADE;

CREATE TYPE carriage_type AS ENUM ('COUPE', 'PLATZKART', 'LUX', 'SEAT');
CREATE TYPE route_status AS ENUM ('ACTIVE', 'INACTIVE');
CREATE TYPE day_of_week AS ENUM (
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'
);
CREATE TYPE train_type AS ENUM ('INTERCITY', 'REGIONAL', 'PASSENGER', 'FAST', 'FIRM');
CREATE TYPE tier_type AS ENUM ('TOP', 'DOWN', 'SEAT');
CREATE TYPE trip_status AS ENUM ('SCHEDULED', 'DEPARTED', 'CANCELLED', 'COMPLETED');
CREATE TYPE ticket_status AS ENUM ('HELD', 'PAID', 'RETURNED', 'EXPIRED');
CREATE TYPE user_role AS ENUM ('PASSENGER', 'ADMIN', 'CONDUCTOR');
CREATE TYPE refund_status AS ENUM ('PENDING', 'COMPLETED', 'REJECTED');

CREATE TABLE IF NOT EXISTS stations (
    station_id UUID DEFAULT uuidv7(),
    station_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,

    CONSTRAINT uq_stations_name_city UNIQUE (station_name, city),
    PRIMARY KEY (station_id)
);

CREATE TABLE IF NOT EXISTS users (
    user_id UUID DEFAULT uuidv7(),
    user_name VARCHAR(50) NOT NULL,
    hashed_password VARCHAR(400) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    user_role user_role NOT NULL DEFAULT 'PASSENGER',

    PRIMARY KEY (user_id)
);

CREATE TABLE IF NOT EXISTS passengers (
    passenger_id UUID DEFAULT uuidv7(),
    user_id UUID NOT NULL,
    passenger_lastname VARCHAR(50) NOT NULL,
    passenger_name VARCHAR(50) NOT NULL,

    PRIMARY KEY (passenger_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS carriage_type_list (
    carriage_type_id UUID DEFAULT uuidv7(),
    carriage_type carriage_type NOT NULL UNIQUE,
    carriage_type_price_multiplier INT NOT NULL DEFAULT 100
        CHECK (carriage_type_price_multiplier > 0),

    PRIMARY KEY (carriage_type_id)
);

CREATE TABLE IF NOT EXISTS routes (
    route_id UUID DEFAULT uuidv7(),
    route_name VARCHAR(100) NOT NULL,
    base_segment_price INT NOT NULL DEFAULT 50 CHECK (base_segment_price > 0),
    route_number VARCHAR(10) NOT NULL UNIQUE,
    route_status route_status NOT NULL DEFAULT 'INACTIVE',
    train_type train_type NOT NULL DEFAULT 'INTERCITY',

    PRIMARY KEY (route_id)
);

CREATE TABLE IF NOT EXISTS route_days (
    route_id UUID NOT NULL,
    day_of_week day_of_week NOT NULL,

    PRIMARY KEY (route_id, day_of_week),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS carriages (
    carriage_id UUID DEFAULT uuidv7(),
    carriage_type_id UUID NOT NULL,
    route_id UUID NOT NULL,
    carriage_number INT NOT NULL CHECK (carriage_number > 0),

    CONSTRAINT uq_carriages_route_number UNIQUE (route_id, carriage_number),
    PRIMARY KEY (carriage_id),
    FOREIGN KEY (carriage_type_id) REFERENCES carriage_type_list (carriage_type_id) ON DELETE RESTRICT,
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS seat_templates_list (
    seat_id UUID DEFAULT uuidv7(),
    carriage_type_id UUID NOT NULL,
    seat_number INT NOT NULL CHECK (seat_number > 0),
    is_side BOOLEAN NOT NULL,
    tier_type tier_type NOT NULL DEFAULT 'DOWN',

    CONSTRAINT uq_seat_templates_type_number UNIQUE (carriage_type_id, seat_number),
    PRIMARY KEY (seat_id),
    FOREIGN KEY (carriage_type_id) REFERENCES carriage_type_list (carriage_type_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS trips (
    trip_id UUID DEFAULT uuidv7(),
    route_id UUID NOT NULL,
    departure_time TIMESTAMPTZ NOT NULL,
    trip_status trip_status NOT NULL DEFAULT 'SCHEDULED',
    delay_minutes INT NOT NULL DEFAULT 0 CHECK (delay_minutes >= 0),

    CONSTRAINT uq_trips_route_departure UNIQUE (route_id, departure_time),
    PRIMARY KEY (trip_id),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS stops (
    stop_id UUID DEFAULT uuidv7(),
    route_id UUID NOT NULL,
    station_id UUID NOT NULL,
    arrival_offset_minutes INT NOT NULL CHECK (arrival_offset_minutes >= 0),
    departure_offset_minutes INT NOT NULL,
    stop_order INT NOT NULL CHECK (stop_order > 0),

    CONSTRAINT chk_stops_offsets CHECK (departure_offset_minutes >= arrival_offset_minutes),
    CONSTRAINT uq_stops_route_order UNIQUE (route_id, stop_order),
    CONSTRAINT uq_stops_route_station UNIQUE (route_id, station_id),
    PRIMARY KEY (stop_id),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE,
    FOREIGN KEY (station_id) REFERENCES stations (station_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS orders (
    order_id UUID DEFAULT uuidv7(),
    user_id UUID NOT NULL,
    total_price INT NOT NULL CHECK (total_price > 0),
    payment_transaction_id TEXT UNIQUE DEFAULT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    hold_expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '10 minutes'),
    paid_at TIMESTAMPTZ NULL DEFAULT NULL,

    PRIMARY KEY (order_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS ticket_segment (
    ticket_id UUID DEFAULT uuidv7(),
    order_id UUID NOT NULL,
    passenger_id UUID NOT NULL,
    trip_id UUID NOT NULL,
    carriage_id UUID NOT NULL,
    seat_id UUID NOT NULL,
    from_stop_id UUID NOT NULL,
    to_stop_id UUID NOT NULL,
    ticket_status ticket_status NOT NULL DEFAULT 'HELD',
    price INT NOT NULL CHECK (price > 0),
    cancelled_at TIMESTAMPTZ NULL DEFAULT NULL,
    boarded_at TIMESTAMPTZ NULL DEFAULT NULL,
    pdf_url TEXT NULL,

    CONSTRAINT chk_ticket_stops CHECK (from_stop_id <> to_stop_id),
    PRIMARY KEY (ticket_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id) ON DELETE RESTRICT,
    FOREIGN KEY (passenger_id) REFERENCES passengers (passenger_id) ON DELETE RESTRICT,
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON DELETE RESTRICT,
    FOREIGN KEY (carriage_id) REFERENCES carriages (carriage_id) ON DELETE RESTRICT,
    FOREIGN KEY (seat_id) REFERENCES seat_templates_list (seat_id) ON DELETE RESTRICT,
    FOREIGN KEY (from_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT,
    FOREIGN KEY (to_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS ticket_snapshot (
    ticket_id UUID NOT NULL,
    passenger_lastname VARCHAR(50) NOT NULL,
    passenger_name VARCHAR(50) NOT NULL,
    from_station_name VARCHAR(100) NOT NULL,
    to_station_name VARCHAR(100) NOT NULL,
    departure_time TIMESTAMPTZ NOT NULL,
    arrival_time TIMESTAMPTZ NOT NULL,

    CONSTRAINT chk_snapshot_times CHECK (arrival_time > departure_time),
    PRIMARY KEY (ticket_id),
    FOREIGN KEY (ticket_id) REFERENCES ticket_segment (ticket_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS refunds (
    refund_id UUID DEFAULT uuidv7(),
    ticket_id UUID NOT NULL UNIQUE,
    amount INT NOT NULL CHECK (amount >= 0),
    reason VARCHAR(255) NULL,
    refund_status refund_status NOT NULL DEFAULT 'COMPLETED',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (refund_id),
    FOREIGN KEY (ticket_id) REFERENCES ticket_segment (ticket_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS system_logs (
    log_id UUID DEFAULT uuidv7(),
    user_id UUID NULL,
    action VARCHAR(100) NOT NULL CHECK (LENGTH(TRIM(action)) > 0),
    metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (log_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE SET NULL
);
```