# Лабораторна робота 5

Юнцов Олександр ІМ-о51

## 1. Вихідна схема

| Таблиця | Первинний ключ | Альтернативні ключі |
|---|---|---|
| `oblast` | `oblast_id` | `name` |
| `city`  | `city_id` | `(name, oblast_id)` |
| `user_account` | `user_id` | `email` |
| `data_source` | `source_id` | немає |
| `air_target` | `target_id` | немає |
| `subscription` | `subscription_id` | `(user_id, city_id)` |
| `alert` | `alert_id` | немає |

Зв'язки: `oblast 1-N city`, `city 1-N subscription`, `user_account 1-N subscription`, `data_source 1-N air_target`, `subscription 1-N alert`, `air_target 1-N alert`.


## 2. Методика перевірки

Для кожної таблиці виконуються такі кроки перевірки:

1. **ФЗ** Функціональні залежності.
2. **1NF** Чи всі значення атомарні, чи немає списків і повторюваних груп.
3. **2NF** Чи є складений первинний ключ. Якщо ключ складається з одного стовпця, часткова залежність неможлива.
4. **3NF** Чи є залежність неключового атрибута від іншого неключового.


## 3. ФЗ та аналіз нормалізації по таблицях

### `oblast`

- ФЗ: `oblast_id - name`; `name - oblast_id` (через `UNIQUE`).
- 1НФ: так, 2НФ: так (ключ простий), 3НФ: так (неключових атрибутів, окрім `name`, немає).

### `city`

- ФЗ: `city_id - oblast_id, name, latitude, longitude, population`; `(name, oblast_id) - city_id, latitude, longitude, population`.
- 1НФ +, 2НФ +, 3НФ +

### `user_account`

- ФЗ: `user_id - full_name, email, telegram_chat_id, created_at`; `email - user_id, full_name, telegram_chat_id, created_at`.
- `telegram_chat_id` теж ідентифікує користувача, але може бути `NULL`, тому окремою ФЗ не вважається.
- 1НФ +, 2НФ +, 3НФ +

### `data_source`

- ФЗ: `source_id - name, source_kind, reliability`.
- Надійність `reliability` є властивістю конкретного джерела, а не його типу, і транзитивної залежності немає.
- `name` не оголошений UNIQUE, тому `name - source_id` не вважається ФЗ.
- 1НФ +, 2НФ +, 3НФ +

### `air_target`

- ФЗ: `target_id - source_id, target_type, status, latitude, longitude, speed_kmh, last_seen_at`.
- `target_type - speed_kmh` незалежні (дрони можуть мати різну швидкість 0, 140, 150);
- `status` не визначає інших атрибутів.
- 1НФ +, 2НФ +, 3НФ +

### `subscription`

- ФЗ: `subscription_id - user_id, city_id, radius_km, min_threat_level, is_active, created_at`; `(user_id, city_id) - subscription_id, radius_km, min_threat_level, is_active, created_at`.
- PK простий, тому часткових залежностей немає.
- 1НФ +, 2НФ +, 3НФ +

### `alert`

- ФЗ: `alert_id - subscription_id, target_id, distance_km, threat_level, created_at, delivery_status`.
- PK простий, тому часткових залежностей немає.
- 1НФ +, 2НФ +, 3НФ +


## 4. Покрокова нормалізація

Початкова схема з початку проектувалася за вимогами 3НФ, тому ніяких суттєвих змін не було внесено.

1. Перехід до 1НФ: Усі стовпці атомарні, повторюваних груп і списків немає. `telegram_chat_id` містить одне значення. Змін немає.
2. Перехід до 2НФ: Усі первинні ключі прості (`SERIAL`), тому часткових залежностей бути не може. Складені ключі `(name, oblast_id)` та `(user_id, city_id)` альтернативні, і від них залежать лише ті атрибути, що залежать від пари повністю. Змін немає.
3. Перехід до 3НФ: Транзитивних залежностей між неключовими атрибутами немає: `oblast` винесено з `city`, `data_source` винесено з `air_target`, `user_account` і `city` винесено з `subscription`. Змін немає.


## 5. Додаткові зміни

Оскільки схема вже відповідає вимогам 3НФ, я вирішив її доповнити, трішки декомпозувати air_target та використати команду ALTER TABLE.

Я створив окрему таблицю TARGET_TYPE де будуть назви(Кинжал, FP-5, FP-7, FP-9, Іскандер, Сапсан, Фламінго, Шахед, Ланцет, Бандероль), типи(дрон, крилата, балістична ракета), їх основні характеристики(макс швидкість, вага) та сам target_type вже буде братися з цієї таблиці

```sql
CREATE TABLE target_type (
    target_type_id SERIAL PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    category       VARCHAR(30)  NOT NULL
                   CONSTRAINT ck_target_category
                   CHECK (category IN ('drone', 'cruise_missile', 'ballistic_missile')),
    max_speed_kmh  INTEGER      CHECK (max_speed_kmh >= 0),
    weight_kg      NUMERIC(8,1) CHECK (weight_kg >= 0)
);

INSERT INTO target_type (name, category, max_speed_kmh, weight_kg) VALUES
    ('Шахед',           'drone',              185,    200),
    ('Ланцет',          'drone',              110,     12),
    ('Бандероль',       'drone',              650,   150),
    ('Фламінго (FP-5)', 'cruise_missile',     900,   6000),
    ('Кинжал',          'ballistic_missile', 12000,  4300),
    ('Іскандер',        'ballistic_missile',  7000,  3800),
    ('Сапсан',          'ballistic_missile', 6000,   3500),
    ('FP-7',            'ballistic_missile', 5400,   NULL),
    ('FP-9',            'ballistic_missile', 8000,   NULL);

-- додаємо зовнішній ключ
ALTER TABLE air_target
    ADD COLUMN target_type_id INTEGER;

-- міграція існуючих даних
UPDATE air_target a
SET target_type_id = (
    SELECT t.target_type_id
    FROM target_type t
    WHERE t.name = CASE a.target_type
                       WHEN 'drone'             THEN 'Шахед'
                       WHEN 'cruise_missile'    THEN 'Фламінго (FP-5)'
                       WHEN 'ballistic_missile' THEN 'Іскандер'
                   END
);

-- обов'язковість і зовнішній ключ
ALTER TABLE air_target
    ALTER COLUMN target_type_id SET NOT NULL;

ALTER TABLE air_target
    ADD CONSTRAINT fk_air_target_type
    FOREIGN KEY (target_type_id) REFERENCES target_type(target_type_id);

-- видаляємо старий текстовий стовпець
ALTER TABLE air_target
    DROP COLUMN target_type;`

```



