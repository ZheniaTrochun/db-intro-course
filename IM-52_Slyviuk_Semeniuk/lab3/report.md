# Лабораторна робота 3: Маніпулювання даними SQL (OLTP)

**Виконали:** Слив'юк Вікторія, Семенюк Ліліана (ІМ-52)
**Предметна область:** мережа фітнес-клубів (схема з ЛР2)

## 1. Файли і порядок запуску

| № | Файл | Що робить | Хто |
|---|---|---|---|
| 1 | `01_oltp_club_client.sql` | запити до Club, Client, Membership, Payment | Слив'юк Вікторія |
| 2 | `02_oltp_trainer_class.sql` | запити до Trainer, GroupClass, Booking | Семенюк Ліліана |

Перед запуском потрібно виконати скрипти ЛР2, щоб таблиці були створені й заповнені.
Файл 2 запускається після файлу 1, бо використовує нову клієнтку (`client_id = 5`), яку додає файл 1.

## 2. Схема

| Таблиця | Стовпці | Ключі |
|---|---|---|
| Club | club_id, name, address, phone | PK club_id |
| Client | client_id, first_name, last_name, phone, email, birth_date, registration_date | PK client_id |
| Membership | membership_id, client_id, club_id, type, price, start_date, end_date | PK membership_id; FK client_id, club_id |
| Payment | payment_id, membership_id, amount, payment_date, method | PK payment_id; FK membership_id |
| Trainer | trainer_id, club_id, first_name, last_name, specialization, phone | PK trainer_id; FK club_id |
| GroupClass | class_id, club_id, trainer_id, name, start_time, duration_minutes, max_participants | PK class_id; FK club_id, trainer_id |
| Booking | booking_id, client_id, class_id, booked_at, status | PK booking_id; FK client_id, class_id; UNIQUE (client_id, class_id) |

Обмеження: `phone`/`email` унікальні, `price > 0`, `amount > 0`, `end_date > start_date`, допустимі значення для `type`, `method`, `status` задані через `CHECK`.

## 3. Що виконано

| Операція | Частина 1 (Вікторія) | Частина 2 (Ліліана) |
|---|---|---|
| SELECT + WHERE | клієнти, діючі абонементи, клієнти клубу, оплати карткою > 1000 | тренери клубу, розклад на дату, записані на заняття |
| INSERT | новий клієнт + абонемент + оплата | нове заняття + запис на нього |
| UPDATE | новий телефон клієнта, продовження абонемента | статус запису `attended`, перенесення заняття |
| DELETE | помилковий дубль оплати | скасований запис на заняття |

**Найкращі практики:**
- кожен `UPDATE` і `DELETE` має `WHERE`, тому змінюється лише 1 потрібний рядок;
- перед зміною і після неї виконується `SELECT` для перевірки;
- пов'язані `INSERT` об'єднані в транзакцію `BEGIN … COMMIT`: або виконуються всі, або жоден.

## 4. Результати

| Скрін | Що показує |
|---|---|
| ![](screenshots/01_insert.png) | новий абонемент клієнтки Анни |
| ![](screenshots/02_update.png) | абонемент продовжено до 2027-01-01 |
| ![](screenshots/03_delete.png) | після видалення дубля залишилась 1 оплата |
| ![](screenshots/04_insert_class.png) | нове заняття і запис на нього |
| ![](screenshots/05_update_booking.png) | статус запису змінено на `attended` |
| ![](screenshots/06_delete_booking.png) | скасованих записів більше немає |
