# Лабораторна робота 5 — нормалізація схеми месенджера

## Вихідна схема та залежності

Вихідні таблиці взято з предметної області лабораторної 3: `users`, `conversations`, `conversation_participants`, `messages`, `attachments`. Ключі й атрибути, які використовує наявний SQL: `user_id`, `conversation_id`, `message_id`, `attachment_id`, `username`, `email`, `title`, `type`, `role`, `joined_at`, `sender_id`, `content`, `sent_at`, `file_name`, `mime_type`, `size_bytes`, `storage_key`.

- `users`: `user_id -> name, username, email, created_at`; кандидатні ключі `user_id`, `username`, `email` (за умови унікальності останніх двох).
- `conversations`: `conversation_id -> title, type`.
- `conversation_participants`: `(conversation_id, user_id) -> role, joined_at`; залежність повна від складеного ключа.
- `messages`: `message_id -> conversation_id, sender_id, content, sent_at`.
- `attachments`: `attachment_id -> message_id, file_name, mime_type, size_bytes, storage_key`.

Атомарні значення забезпечують 1НФ. Залежності в таблиці учасників повні щодо складеного ключа, тому вона в 2НФ. В інших таблицях ключ одноатрибутний. Імена авторів та назви чатів не дублюються у повідомленнях: вони зберігаються в окремих таблицях та дістаються через FK. За цих припущень вихідні таблиці вже відповідають 3НФ; штучна декомпозиція коректних таблиць не потрібна.

## Демонстрація усунення надлишковості

Для демонстрації розглянемо звітну таблицю, яка часто виникає після експорту JOIN:

`message_export(message_id, conversation_id, conversation_title, sender_id, sender_name, content, sent_at)`.

У ній `message_id -> conversation_id, sender_id, content, sent_at`; `conversation_id -> conversation_title`; `sender_id -> sender_name`. Ключ — `message_id`. Таблиця атомарна (1НФ), однак має транзитивні залежності `message_id -> conversation_id -> conversation_title` і `message_id -> sender_id -> sender_name`, тому не є 3НФ. Перейменування чату або користувача вимагало б оновити багато рядків; видалення останнього повідомлення могло б втратити єдиний запис про чат/автора.

Декомпозиція до 3НФ:

1. **1НФ:** кожне повідомлення — окремий рядок, текст і часові мітки зберігаються атомарно. Повторені назви/імена ще дозволені.
2. **2НФ:** ключ `message_id` не складений, отже часткових залежностей немає; структура не змінюється.
3. **3НФ:** винести факти про чат та користувача до `conversations` і `users`; у `messages` лишити їхні зовнішні ключі. Це усуває транзитивні залежності.

## Фінальна схема

SQL-скрипт `normalized_schema.sql` створює п'ять таблиць із PK/FK, унікальними логінами й перевірками. Він є цільовою нормалізованою схемою месенджера, сумісною з назвами та типами UUID у даних лабораторної 3. Міграційний скрипт не видаляє дані автоматично; спочатку експортуйте потрібні дані, якщо застосовуєте схему до наявної БД.

```mermaid
erDiagram
  users ||--o{ conversation_participants : joins
  conversations ||--o{ conversation_participants : has
  users ||--o{ messages : sends
  conversations ||--o{ messages : contains
  messages ||--o{ attachments : includes
```

## ALTER TABLE для переходу з експортної таблиці

`message_export` є тимчасовим денормалізованим поданням, а не таблицею джерела. Перехід даних слід робити до створення/заповнення кінцевих таблиць; після перевірки імпорту експортний об'єкт можна прибрати:

```sql
-- Представлення було лише для звіту; його можна відтворювати з нормалізованих таблиць.
DROP VIEW IF EXISTS message_export;
```

Поточні п'ять таблиць не потребують `ALTER TABLE` для нормалізації: вони вже розділяють факти за сутностями.
