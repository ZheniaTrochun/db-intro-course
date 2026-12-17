# Лабораторна робота 5: Нормалізація бази даних

**Виконали:** Слив'юк Вікторія, Семенюк Ліліана (ІМ-52)
**Предметна область:** мережа фітнес-клубів (схема з ЛР2)

## 1. Файли і порядок запуску

| № | Файл | Що робить | Хто |
|---|---|---|---|
| 1 | `01_alter_club_membership.sql` | `ALTER TABLE` для Club і Membership, нова таблиця Tariff | Слив'юк Вікторія |
| 2 | `02_alter_groupclass.sql` | `ALTER TABLE` для GroupClass, перевірка запитів ЛР4 | Семенюк Ліліана |
| 3 | `03_schema_3nf_part1.sql` | фінальна схема з нуля: Club, Client, Tariff, Membership, Payment | Слив'юк Вікторія |
| 4 | `04_schema_3nf_part2.sql` | фінальна схема з нуля: Trainer, GroupClass, Booking | Слив'юк Вікторія |
| 5 | `er-diagram-3nf.png` | ER-діаграма після нормалізації | Слив'юк Вікторія |

Файли 1–2 переводять наявну базу ЛР2 у 3НФ (міграція, запускати після скриптів ЛР2).
Файли 3–4 створюють ту саму 3НФ-схему з нуля разом із тестовими даними (запускати 3, потім 4).

## 2. Початкова схема (ЛР2)

| Таблиця | Атрибути | Ключ |
|---|---|---|
| Club | club_id, name, address, phone | PK club_id |
| Client | client_id, first_name, last_name, phone, email, birth_date, registration_date | PK client_id; UNIQUE phone, email |
| Membership | membership_id, client_id, club_id, type, price, start_date, end_date | PK membership_id |
| Payment | payment_id, membership_id, amount, payment_date, method | PK payment_id |
| Trainer | trainer_id, club_id, first_name, last_name, specialization, phone | PK trainer_id; UNIQUE phone |
| GroupClass | class_id, club_id, trainer_id, name, start_time, duration_minutes, max_participants | PK class_id |
| Booking | booking_id, client_id, class_id, booked_at, status | PK booking_id; UNIQUE (client_id, class_id) |

## 3. Функціональні залежності початкової схеми

| Таблиця | Функціональні залежності |
|---|---|
| Club | club_id → name, address, phone |
| Client | client_id → first_name, last_name, phone, email, birth_date, registration_date; phone → client_id; email → client_id |
| Membership | membership_id → client_id, club_id, type, price, start_date, end_date; **(club_id, type) → price** |
| Payment | payment_id → membership_id, amount, payment_date, method |
| Trainer | trainer_id → club_id, first_name, last_name, specialization, phone; phone → trainer_id |
| GroupClass | class_id → club_id, trainer_id, name, start_time, duration_minutes, max_participants; **trainer_id → club_id** |
| Booking | booking_id → client_id, class_id, booked_at, status; (client_id, class_id) → booking_id |

Залежності, виділені жирним, порушують 3НФ.

## 4. Оцінка нормальних форм початкової схеми

- **Club** — не в 1НФ: поле `address` містить одразу два значення (місто і вулицю).
- **Membership** — у 2НФ, але не в 3НФ: `price` залежить від пари (club_id, type), а не від ключа `membership_id`.
- **GroupClass** — у 2НФ, але не в 3НФ: `club_id` можна визначити через `trainer_id` (транзитивна залежність).
- **Client, Payment, Trainer, Booking** — уже в 3НФ: усі неключові атрибути залежать лише від первинного ключа.

Отже, через Club початкова схема не задовольняє навіть 1НФ. Після виправлення Club уся схема в 2НФ, але Membership і GroupClass ще потрібно привести до 3НФ.

## 5. Крок 1: перехід до 1НФ (Club)

**Проблема.** Значення `'Київ, вул. Хрещатик 10'` неатомарне: у ньому і місто, і вулиця. Неможливо зручно вибрати клуби одного міста, а місто може бути записане по-різному («Київ», «м. Київ»).

**До:** `Club(club_id, name, address, phone)`
**Після:** `Club(club_id, name, city, address, phone)`

```sql
ALTER TABLE Club ADD COLUMN city VARCHAR(50);

UPDATE Club
SET city    = split_part(address, ', ', 1),
    address = split_part(address, ', ', 2);

ALTER TABLE Club ALTER COLUMN city SET NOT NULL;
```

**Чому це усуває аномалію:** кожна комірка містить одне значення, і за містом можна фільтрувати та групувати.

## 6. Крок 2: перевірка 2НФ

Часткова залежність можлива лише тоді, коли первинний ключ складений. У всіх таблиць ключ — один стовпець (`*_id`), тому часткових залежностей немає.
Єдиний складений потенційний ключ — `(client_id, class_id)` у Booking. Атрибути `booked_at` і `status` залежать від усього запису (конкретний клієнт на конкретне заняття), а не лише від клієнта чи лише від заняття.
Отже, після кроку 1 **уся схема в 2НФ**, змін не потрібно.

## 7. Крок 3: перехід до 3НФ

### 7.1 Membership → Membership + Tariff

**Проблема.** У Membership є залежність `membership_id → (club_id, type) → price`: ціна визначається тарифом клубу, а не конкретним абонементом. Аномалії:
- **оновлення:** щоб змінити ціну місячного абонемента в клубі «Центр», треба оновити всі такі рядки, і легко отримати різні ціни одного тарифу;
- **вставки:** не можна записати новий тариф клубу, поки його ніхто не купив;
- **видалення:** якщо видалити єдиний абонемент `quarterly` у «Поділ», зникне і його ціна.

**До:** `Membership(membership_id, client_id, club_id, type, price, start_date, end_date)`
**Після:**
- `Tariff(tariff_id PK, club_id FK → Club, type, price, UNIQUE (club_id, type))`
- `Membership(membership_id PK, client_id FK → Client, tariff_id FK → Tariff, start_date, end_date)`

```sql
CREATE TABLE Tariff (
    tariff_id SERIAL PRIMARY KEY,
    club_id   INTEGER NOT NULL REFERENCES Club(club_id),
    type      VARCHAR(20) NOT NULL CHECK (type IN ('monthly', 'quarterly', 'yearly')),
    price     NUMERIC(8,2) NOT NULL CHECK (price > 0),
    UNIQUE (club_id, type)
);

INSERT INTO Tariff (club_id, type, price)
SELECT DISTINCT club_id, type, price FROM Membership ORDER BY club_id, type;

ALTER TABLE Membership ADD COLUMN tariff_id INTEGER REFERENCES Tariff(tariff_id);

UPDATE Membership m SET tariff_id = t.tariff_id
FROM Tariff t WHERE t.club_id = m.club_id AND t.type = m.type;

ALTER TABLE Membership ALTER COLUMN tariff_id SET NOT NULL;
ALTER TABLE Membership DROP COLUMN club_id, DROP COLUMN type, DROP COLUMN price;
```

**Чому це усуває аномалію:** ціна кожного тарифу зберігається один раз. Тариф можна додати ще до першого продажу, а видалення абонемента не впливає на ціни.
Сума оплати лишається в Payment (`amount`), бо це факт конкретної оплати: вона може бути частиною ціни (розстрочка) або зі знижкою.

ФЗ після: `tariff_id → club_id, type, price`; `(club_id, type) → tariff_id`; `membership_id → client_id, tariff_id, start_date, end_date`.

### 7.2 GroupClass: видалення club_id

**Проблема.** Тренер працює в одному клубі (`trainer_id → club_id`), тому `class_id → trainer_id → club_id` — транзитивна залежність. Аномалія **неузгодженості:** можна записати заняття з `club_id = 2` і тренером із клубу 1. Якщо тренер переходить в інший клуб, треба оновлювати ще й усі його заняття.

Спочатку перевіряємо, що суперечностей у даних немає (0 рядків):

```sql
SELECT g.class_id FROM GroupClass g
JOIN Trainer t ON t.trainer_id = g.trainer_id
WHERE g.club_id <> t.club_id;
```

**До:** `GroupClass(class_id, club_id, trainer_id, name, start_time, duration_minutes, max_participants)`
**Після:** `GroupClass(class_id, trainer_id, name, start_time, duration_minutes, max_participants)`

```sql
ALTER TABLE GroupClass DROP COLUMN club_id;
```

**Чому це усуває аномалію:** клуб заняття зберігається в одному місці (у тренера), тож суперечність неможлива. Клуб заняття отримуємо через `JOIN Trainer`.

ФЗ після: `class_id → trainer_id, name, start_time, duration_minutes, max_participants`.

## 8. Фінальна схема (3НФ)

| Таблиця | Атрибути | Ключі |
|---|---|---|
| Club | club_id, name, city, address, phone | PK club_id |
| Client | client_id, first_name, last_name, phone, email, birth_date, registration_date | PK client_id; UNIQUE phone, email |
| Tariff | tariff_id, club_id, type, price | PK tariff_id; FK club_id → Club; UNIQUE (club_id, type) |
| Membership | membership_id, client_id, tariff_id, start_date, end_date | PK membership_id; FK client_id → Client, tariff_id → Tariff |
| Payment | payment_id, membership_id, amount, payment_date, method | PK payment_id; FK membership_id → Membership |
| Trainer | trainer_id, club_id, first_name, last_name, specialization, phone | PK trainer_id; FK club_id → Club; UNIQUE phone |
| GroupClass | class_id, trainer_id, name, start_time, duration_minutes, max_participants | PK class_id; FK trainer_id → Trainer |
| Booking | booking_id, client_id, class_id, booked_at, status | PK booking_id; FK client_id → Client, class_id → GroupClass; UNIQUE (client_id, class_id) |

У кожній таблиці всі неключові атрибути залежать лише від первинного ключа, тому схема в **3НФ**. Повні `CREATE TABLE` — у файлах `03_schema_3nf_part1.sql` і `04_schema_3nf_part2.sql`.

![ER-діаграма після нормалізації](er-diagram-3nf.png)

## 9. Перевірка після нормалізації

Після міграції дані перезавантажено й виконано запити з ЛР4:
- виручка клубів збігається з ЛР4: Центр 8 300, Поділ 2 100, Оболонь 850 (тепер через `Club → Tariff → Membership → Payment`);
- кожне заняття належить своєму клубу (через `Trainer`): 2 / 2 / 1 / 0 записів;
- обмеження цілісності працюють, наприклад другий тариф `monthly` для того самого клубу не вставиться через `UNIQUE (club_id, type)`.

## 10. Скріни

| Скрін | Що показує |
|---|---|
| ![](screenshots/01_club_1nf.png) | Club після 1НФ: окремі `city` і `address` |
| ![](screenshots/02_tariff_3nf.png) | Membership після 3НФ: `tariff_id` замість `club_id, type, price` |
| ![](screenshots/03_tariff_table.png) | нова таблиця Tariff: кожна ціна зберігається один раз |
| ![](screenshots/04_groupclass_3nf.png) | GroupClass без `club_id`, запити працюють |
| ![](screenshots/05_final_schema_check.png) | перевірка фінальної схеми |

## 11. Висновок

Нормалізація прибрала неатомарне поле адреси (1НФ) і дві транзитивні залежності (3НФ). Ціни тепер зберігаються один раз у Tariff, а клуб заняття визначається через тренера.
Таблиць стало на одну більше (Tariff), а деякі запити потребують додаткового `JOIN`. Це прийнятна ціна за відсутність дублювання та аномалій.