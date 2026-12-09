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



