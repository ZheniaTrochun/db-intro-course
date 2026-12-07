# Лабораторна робота №5: нормалізація бази даних
**Тема:** Інформаційна система кінотеатру  
**Виконав:** Євмененко Дмитро Олександрович  
**Група:** ІМ-51

## Файли та порядок запуску
- `01_schema_3nf.sql` — видаляє старі таблиці й створює нову схему (3НФ).
- `02_data_3nf.sql` — заповнює таблиці тестовими даними для нової схеми.
- `03_check_3nf.sql` — контрольні запити та перевірка обмежень.
- `migration_from_lab2.sql` — команди `ALTER TABLE`, які переводять базу з лабораторної роботи №2 на нову схему зі збереженням даних.
- `er_3nf.png` — оновлена ER-діаграма.

Нову схему можна отримати двома способами:
1. З нуля: `01_schema_3nf.sql`, потім `02_data_3nf.sql`, потім `03_check_3nf.sql`.
2. З бази лабораторної роботи №2: спочатку скрипт 2-ї лабораторної, потім `migration_from_lab2.sql`, потім `03_check_3nf.sql`.

## 1. Початкова схема (лабораторна робота №2)
- `hall(hallid PK, hallnumber, totalseats)`
- `seat(seatid PK, hallid FK, rownumber, seatnumber, seattype)`
- `client(clientid PK, fullname, email UK, phone)`
- `movie(movieid PK, title, genre, releaseyear, baseprice)`
- `"ORDER"(orderid PK, clientid FK, orderdate)`
- `ticket(ticketid PK, orderid FK, movieid FK, seatid FK, showtime)`
- `payment(paymentid PK, orderid FK, amount, paymentdate, paymentmethod)`

## 2. Функціональні залежності початкової схеми
- `hall`:
  - `hallid -> hallnumber, totalseats`
  - `hallnumber -> hallid`
- `seat`:
  - `seatid -> hallid, rownumber, seatnumber, seattype`
  - `(hallid, rownumber, seatnumber) -> seatid`
- `client`:
  - `clientid -> fullname, email, phone`
  - `email -> clientid`
- `movie`:
  - `movieid -> title, genre, releaseyear, baseprice`
- `"ORDER"`:
  - `orderid -> clientid, orderdate`
- `ticket`:
  - `ticketid -> orderid, movieid, seatid, showtime`
  - `(seatid, showtime) -> ticketid`
- `payment`:
  - `paymentid -> orderid, amount, paymentdate, paymentmethod`

## 3. Надлишковість та аномалії
- **Таблиця `client`:** повне ім'я зберігається в одному полі `fullname`. Через це складно шукати й сортувати за окремими частинами імені, а при міграції доводиться розбивати рядок.
- **Таблиця `hall`:** тип/формат залу (`2D`, `3D`, `VIP`) фактично вшитий у назву `hallnumber`. Якщо додавати опис чи параметри типу залу без окремої таблиці, виникає ризик дублювання тексту та аномалій при оновленні або видаленні залів.
- **Таблиці `seat` і `ticket`:** без обмежень унікальності `(hallid, rownumber, seatnumber)` та `(seatid, showtime)` можливі дублікати місць і повторне бронювання одного місця на той самий час сеансу.

## 4. Нормальна форма початкової схеми
- `client`: не в 1НФ, оскільки `fullname` не є атомарним атрибутом.
- `seat`, `movie`, `"ORDER"`, `ticket`, `payment`: первинні ключі прості, часткових і транзитивних залежностей у межах описаних полів немає (відповідають вимогам 1НФ–3НФ з урахуванням додавання обмежень унікальності).
- `hall`: після виділення довідника `hall_type` усувається потенційна надлишковість типів залів та приводиться до 3НФ.

## 5. Нормалізація крок за кроком

### 5.1. Перехід до 1НФ
Розділяємо `client.fullname` на атомарні атрибути `last_name`, `first_name`, `middle_name` і додаємо `registered_at`:

```sql
ALTER TABLE client ADD COLUMN last_name VARCHAR(50);
ALTER TABLE client ADD COLUMN first_name VARCHAR(50);
ALTER TABLE client ADD COLUMN middle_name VARCHAR(50);
ALTER TABLE client ADD COLUMN registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;

UPDATE client
SET last_name   = split_part(fullname, ' ', 1),
    first_name  = NULLIF(split_part(fullname, ' ', 2), ''),
    middle_name = NULLIF(split_part(fullname, ' ', 3), '');

UPDATE client
SET first_name = last_name
WHERE first_name IS NULL;

ALTER TABLE client ALTER COLUMN last_name SET NOT NULL;
ALTER TABLE client ALTER COLUMN first_name SET NOT NULL;
ALTER TABLE client DROP COLUMN fullname;
```
### 5.2. Перехід до 2НФ
Усі таблиці мають прості первинні ключі (`hallid`, `seatid`, `clientid`, `movieid`, `orderid`, `ticketid`, `paymentid`), а складова унікальність реалізується через UNIQUE ((hallid, rownumber, seatnumber) та (seatid, showtime)). Часткових залежностей немає — схема в 2НФ.

### 5.3. Перехід до 3НФ
Виділяємо довідник hall_type, прив'язуємо його до hall через hall_type_id та додаємо обмеження унікальності:

```sql
CREATE TABLE IF NOT EXISTS hall_type (
    hall_type_id SERIAL PRIMARY KEY,
    type_name    VARCHAR(50) NOT NULL UNIQUE,
    description  TEXT
);

ALTER TABLE hall ADD COLUMN hall_type_id INTEGER;
ALTER TABLE hall ALTER COLUMN hall_type_id SET NOT NULL;
ALTER TABLE hall ADD CONSTRAINT fk_hall_hall_type
    FOREIGN KEY (hall_type_id) REFERENCES hall_type(hall_type_id);
ALTER TABLE hall ADD CONSTRAINT uq_hall_number UNIQUE (hallnumber);

ALTER TABLE seat ADD CONSTRAINT uq_seat_hall_row_num
    UNIQUE (hallid, rownumber, seatnumber);

ALTER TABLE ticket ADD CONSTRAINT uq_ticket_seat_showtime
    UNIQUE (seatid, showtime);
```

Усі неключові поля залежать лише від відповідних первинних ключів — схема приведена до 3НФ.

## 6. Підсумкова схема (3НФ)
* `hall_type(hall_type_id PK, type_name UNIQUE, description)`
* `hall(hallid PK, hall_type_id FK -> hall_type, hallnumber UNIQUE, totalseats)`
* `seat(seatid PK, hallid FK -> hall, rownumber, seatnumber, seattype; UNIQUE (hallid, rownumber, seatnumber))`
* `client(clientid PK, last_name, first_name, middle_name, email UNIQUE, phone, registered_at)`
* `movie(movieid PK, title, genre, releaseyear, baseprice)`
* `"ORDER"(orderid PK, clientid FK -> client, orderdate)`
* `ticket(ticketid PK, orderid FK -> "ORDER", movieid FK -> movie, seatid FK -> seat, showtime; UNIQUE (seatid, showtime))`
* `payment(paymentid PK, orderid FK -> "ORDER", amount, paymentdate, paymentmethod)`

Повні команди `CREATE TABLE` наведено у файлі `01_schema_3nf.sql`.

### Оновлена ER-діаграма

![Оновлена ER-діаграма (3НФ)](er_3nf.png)

## 7. Що не нормалізували і чому
* Жанр (`movie.genre`) та спосіб оплати (`paymentmethod`) залишені текстовими полями, щоб не ускладнювати вибірки зайвими `JOIN` на поточному етапі.
* Зупинились на 3НФ, оскільки вона прибирає основні аномалії без зайвого ускладнення структури.

## 8. Перевірка після змін
Файл `03_check_3nf.sql` перевіряє:
1. Кількість рядків у всіх таблицях після завантаження даних.
2. Коректне збирання повного імені клієнта з `last_name`, `first_name` і `middle_name`.
3. Вибірку залів разом із типом та описом через `JOIN` з `hall_type`.
4. Спрацювання обмежень зовнішніх ключів та унікальності при некоректних вставках.

## 9. Припущення
* Усі початкові імена клієнтів у тестових даних коректно розбиваються через `split_part`.
* Скрипти `01_schema_3nf.sql` та `02_data_3nf.sql` запускаються у чистій або цільовій базі PostgreSQL.

## 10. Висновок
У лабораторній роботі проведено аналіз функціональних залежностей бази даних кінотеатру та приведено схему до 3НФ: розділено ПІБ клієнта, винесено довідник `hall_type`, додано обмеження унікальності та перевірено роботу схеми в PostgreSQL.