# Лабораторна робота 2: ER-діаграма → схема PostgreSQL

**Виконали:** Слив'юк Вікторія, Семенюк Ліліана (ІМ-52)
**Предметна область:** мережа фітнес-клубів (модель з ЛР1)

## 1. Файли і порядок запуску

| № | Файл | Таблиці | Хто |
|---|---|---|---|
| 1 | `01_club_client_membership.sql` | Club, Client, Membership, Payment | Слив'юк Вікторія |
| 2 | `02_trainer_class_booking.sql` | Trainer, GroupClass, Booking | Семенюк Ліліана |

Файл 1 запускається першим, бо таблиці з файлу 2 посилаються на `Club` і `Client`.
Кожен файл починається з `DROP TABLE IF EXISTS`, тому його можна запускати повторно.

## 2. Схема

| Таблиця | Первинний ключ | Зовнішні ключі |
|---|---|---|
| Club | club_id | — |
| Client | client_id | — |
| Membership | membership_id | client_id → Client, club_id → Club |
| Payment | payment_id | membership_id → Membership |
| Trainer | trainer_id | club_id → Club |
| GroupClass | class_id | club_id → Club, trainer_id → Trainer |
| Booking | booking_id | client_id → Client, class_id → GroupClass |

Назви таблиць і атрибутів збігаються з ER-моделлю ЛР1. Зв'язок M:N між Client і GroupClass реалізовано окремою таблицею Booking з двома зовнішніми ключами.

## 3. Обмеження

| Таблиця | Обмеження |
|---|---|
| Client | `phone`, `email` — NOT NULL, UNIQUE; `registration_date` DEFAULT CURRENT_DATE |
| Membership | `type IN ('monthly','quarterly','yearly')`; `price > 0`; `end_date > start_date` |
| Payment | `amount > 0`; `method IN ('cash','card')` |
| Trainer | `phone` — NOT NULL, UNIQUE |
| GroupClass | `duration_minutes > 0`; `max_participants > 0` |
| Booking | `status IN ('booked','attended','cancelled')`; `booked_at` DEFAULT CURRENT_TIMESTAMP; `UNIQUE (client_id, class_id)` |

Типи даних: `SERIAL` для ключів, `VARCHAR` для тексту, `NUMERIC(8,2)` для грошей, `DATE`/`TIMESTAMP` для дат і часу, `SMALLINT` для невеликих чисел.

**Припущення:** правила «записів на заняття не більше ніж `max_participants`» і «сума оплат не більша за ціну абонемента» залежать від кількох рядків, тому простим `CHECK` їх не задати. Їх буде перевірено запитами в наступних лабораторних.

## 4. Тестові дані

| Таблиця | Рядків |
|---|---|
| Club | 3 |
| Client | 4 |
| Membership | 4 |
| Payment | 5 |
| Trainer | 3 |
| GroupClass | 4 |
| Booking | 5 |

## 5. Результати запитів

![Club](screenshots/club.png)
![Client](screenshots/client.png)
![Membership](screenshots/membership.png)
![Payment](screenshots/payment.png)
![Trainer](screenshots/trainer.png)
![GroupClass](screenshots/groupclass.png)
![Booking](screenshots/booking.png)