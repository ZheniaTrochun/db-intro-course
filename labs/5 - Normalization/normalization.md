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






