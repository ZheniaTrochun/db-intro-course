# Лабораторна робота 5. Нормалізація бази даних

**Тема:** Система управління бібліотекою  
**Виконав:** Плескач Арсен Олександрович, група ІМ-53

**Файли:** `lab5_migration.sql` (ALTER TABLE для існуючої бази), `lab5_schema.sql` (повна схема в 3НФ з нуля), `ER-diagram-lab5.png` (оновлена ER-діаграма)

## Мета роботи

Проаналізувати схему бази даних бібліотеки, створену в лабораторних роботах 1-3, знайти надлишковість даних і аномалії, записати функціональні залежності, визначити нормальну форму кожної таблиці та привести схему до третьої нормальної форми.

## 1. Вихідні дані

Схема з ЛР2 будувалася одразу з ER-діаграми, тому більшість таблиць уже має окремі ключі та зовнішні посилання. Але дані, з якими працює бібліотека, спочатку існували в зовсім іншому вигляді. Як з'ясувалося на співбесіді в ЛР1, видачу книг вели в Excel: один рядок журналу на одну видачу, і в цьому рядку записувалося все одразу - хто взяв книгу, яку саме, її автори, видавництво, хто видав.

Саме цей журнал я взяв за початкову ненормалізовану схему. На ньому зручно показати весь шлях нормалізації від початку до кінця: 1НФ, 2НФ, 3НФ. Після цього в розділі 6 окремо перевіряються таблиці схеми ЛР2, і там знаходяться проблеми, які довелося виправити вже в реальній базі.

## 2. Початкова ненормалізована схема

Журнал видачі як одне відношення:

```
JOURNAL (
    inventory_number, loan_date, due_date, return_date, renewal_count, fine_amount,
    card_number, reader_name, reader_phone, reader_status,
    isbn, title, publish_year, page_count, language, genre,
    publisher, publisher_city,
    copy_condition, shelf_location,
    librarian_name, librarian_position,
    AUTHORS { author_name, author_country, author_order }   -- повторювана група
)
```

Кілька рядків журналу (показано не всі стовпці):

| inventory_number | loan_date | reader_name | title | publisher | publisher_city | AUTHORS | librarian_name |
| --- | --- | --- | --- | --- | --- | --- | --- |
| А-0102 | 2026-10-01 | Коваленко Андрій | Лісова пісня | Знання | Київ | Українка Леся (Україна, 1) | Мельник Ірина |
| А-0106 | 2026-11-25 | Коваленко Андрій | Vita Nostra | КСД | Харків | Дяченко Марина (Україна, 1); Дяченко Сергій (Україна, 2) | Ткачук Дмитро |
| А-0108 | 2026-12-05 | Литвин Олег | 1984 | КСД | Харків | Орвелл Джордж (Велика Британія, 1) | Мельник Ірина |
| А-0102 | 2026-12-10 | Мороз Катерина | Лісова пісня | Знання | Київ | Українка Леся (Україна, 1) | Ткачук Дмитро |

Уже з чотирьох рядків видно проблеми: дані про "Лісову пісню" та її автора записані двічі, місто видавництва КСД повторюється в кожній видачі будь-якої його книги, а в клітинці AUTHORS може бути кілька авторів одразу.

### 2.1. Припущення

Функціональні залежності випливають із правил предметної області, тому спочатку зафіксую ці правила:

- один примірник не можуть видати двічі в один і той самий день, тому видачу однозначно визначає пара (inventory_number, loan_date);
- у журналі автор, читач і бібліотекар записувались за ПІБ, і в межах цієї бібліотеки ПІБ їх розрізняє;
- кожне видавництво має одне місто;
- список авторів і їхній порядок на обкладинці визначаються виданням (isbn), а не конкретною видачею;
- строк повернення бібліотекар встановлює під час видачі (за замовчуванням 14 днів), тому due_date не обчислюється автоматично з loan_date;
- штраф дорівнює 5 грн за кожен день між due_date і return_date.

### 2.2. Функціональні залежності

Мінімальний набір ФЗ для журналу:

| № | Функціональна залежність | Зміст |
| --- | --- | --- |
| ФЗ1 | inventory_number -> isbn, copy_condition, shelf_location | примірник належить одному виданню, має стан і місце |
| ФЗ2 | isbn -> title, publish_year, page_count, language, genre, publisher | дані видання |
| ФЗ3 | publisher -> publisher_city | місто видавництва |
| ФЗ4 | isbn, author_name -> author_order | порядок автора в конкретному виданні |
| ФЗ5 | author_name -> author_country | країна автора |
| ФЗ6 | inventory_number, loan_date -> card_number, librarian_name, due_date, return_date, renewal_count | дані видачі |
| ФЗ7 | due_date, return_date -> fine_amount | штраф обчислюється з дат |
| ФЗ8 | card_number -> reader_name, reader_phone, reader_status | дані читача |
| ФЗ9 | librarian_name -> librarian_position | посада бібліотекаря |

Чому набір мінімальний. Праві частини розкладаються на окремі атрибути, тут вони записані разом лише для компактності. Жодну ФЗ не можна вивести з інших: наприклад, inventory_number -> title у списку немає, бо вона випливає з ФЗ1 і ФЗ2. Ліві частини ФЗ4, ФЗ6 і ФЗ7 скоротити не можна: порядок автора залежить і від видання, і від автора, дані видачі - і від примірника, і від дати, а штраф - від обох дат.

Окрім ФЗ, є ще багатозначна залежність isbn ->> author_name: набір авторів визначається виданням. Саме тому під час нормалізації група авторів зрештою прив'язується до isbn.

### 2.3. Нормальна форма початкової схеми

Журнал не перебуває навіть у 1НФ. Атрибут AUTHORS є повторюваною групою: в одній клітинці записано кілька авторів, а кожен автор сам складається з трьох значень. Через це неможливо, наприклад, коректно знайти всі книги Сергія Дяченка або змінити країну одного автора, не розбираючи рядок тексту.

## 3. Крок 1: приведення до 1НФ

Повторювану групу AUTHORS виношу в окреме відношення. До нього переходить ключ батьківського рядка (inventory_number, loan_date), а щоб відрізнити авторів однієї видачі, до ключа додається author_name.

| Відношення | Первинний ключ | Інші атрибути | Зовнішні ключі |
| --- | --- | --- | --- |
| J1 | inventory_number, loan_date | due_date, return_date, renewal_count, fine_amount, card_number, reader_name, reader_phone, reader_status, isbn, title, publish_year, page_count, language, genre, publisher, publisher_city, copy_condition, shelf_location, librarian_name, librarian_position | - |
| J1_AUTHOR | inventory_number, loan_date, author_name | author_country, author_order | (inventory_number, loan_date) -> J1 |

Тепер у кожній клітинці одне атомарне значення, і обидва відношення в 1НФ. Але в 2НФ вони не перебувають, бо ключі складені, а частина атрибутів залежить лише від частини ключа:

- у J1 атрибути примірника й видання залежать тільки від inventory_number (ФЗ1, а через неї ФЗ2 і ФЗ3), а не від усього ключа;
- у J1_AUTHOR author_country залежить тільки від author_name (ФЗ5), а author_order - від inventory_number і author_name, без loan_date (через ФЗ1 і ФЗ4).

Через це в 1НФ зберігаються всі три класичні аномалії:

- вставки: новий примірник не можна внести, поки його ніхто не взяв, бо без loan_date немає ключа;
- видалення: якщо видалити єдину видачу примірника, разом з нею зникають усі дані про цей примірник і видання;
- оновлення: щоб виправити назву книги чи країну автора, треба змінити всі рядки всіх видач цієї книги.

## 4. Крок 2: приведення до 2НФ

Атрибути, що залежать від частини ключа, виносяться в окремі відношення, ключем яких стає ця частина.

З J1 виділяю дані примірника (залежать від inventory_number). Решта стосується саме видачі і залежить від повного ключа:

| Відношення | Первинний ключ | Інші атрибути | Зовнішні ключі |
| --- | --- | --- | --- |
| COPY_2 | inventory_number | isbn, copy_condition, shelf_location, title, publish_year, page_count, language, genre, publisher, publisher_city | - |
| LOAN_2 | inventory_number, loan_date | due_date, return_date, renewal_count, fine_amount, card_number, reader_name, reader_phone, reader_status, librarian_name, librarian_position | inventory_number -> COPY_2 |

J1_AUTHOR розкладається на дані автора та авторство. За ФЗ1 inventory_number визначає isbn, а за багатозначною залежністю з п. 2.2 список авторів належить виданню, тому в авторстві inventory_number замінюю на isbn. Від loan_date авторство не залежить зовсім, тож проміжне відношення (inventory_number, loan_date, author_name) не несе жодного нового факту: його можна відновити з'єднанням, і воно відкидається.

| Відношення | Первинний ключ | Інші атрибути | Зовнішні ключі |
| --- | --- | --- | --- |
| AUTHOR_2 | author_name | author_country | - |
| BOOK_AUTHOR_2 | isbn, author_name | author_order | author_name -> AUTHOR_2 |

Тепер у LOAN_2 і BOOK_AUTHOR_2 кожен неключовий атрибут залежить від усього складеного ключа, а COPY_2 і AUTHOR_2 мають простий ключ. Усі чотири відношення в 2НФ. Аномалії вставки та видалення примірників зникли: примірник існує незалежно від видач.

До 3НФ ще не дотягують COPY_2 і LOAN_2, бо в них є транзитивні залежності:

- COPY_2: inventory_number -> isbn -> title, publish_year, ... (ФЗ1, ФЗ2) та isbn -> publisher -> publisher_city (ФЗ3);
- LOAN_2: ключ -> card_number -> reader_name, reader_phone, reader_status (ФЗ8);
- LOAN_2: ключ -> librarian_name -> librarian_position (ФЗ9);
- LOAN_2: ключ -> (due_date, return_date) -> fine_amount (ФЗ7).

Наслідок той самий: дані видання повторюються в кожному примірнику, дані читача - в кожній його видачі, місто видавництва - в кожній його книзі.

## 5. Крок 3: приведення до 3НФ

Кожна транзитивна залежність виноситься в окреме відношення, де її детермінант стає ключем.

| Відношення | Первинний ключ | Інші атрибути | Зовнішні ключі |
| --- | --- | --- | --- |
| PUBLISHER | publisher | publisher_city | - |
| BOOK | isbn | title, publish_year, page_count, language, genre, publisher | publisher -> PUBLISHER |
| BOOK_COPY | inventory_number | isbn, copy_condition, shelf_location | isbn -> BOOK |
| AUTHOR | author_name | author_country | - |
| BOOK_AUTHOR | isbn, author_name | author_order | isbn -> BOOK, author_name -> AUTHOR |
| MEMBER | card_number | reader_name, reader_phone, reader_status | - |
| LIBRARIAN | librarian_name | librarian_position | - |
| LOAN | inventory_number, loan_date | card_number, librarian_name, due_date, return_date, renewal_count | inventory_number -> BOOK_COPY, card_number -> MEMBER, librarian_name -> LIBRARIAN |
| FINE_PAYMENT | inventory_number, loan_date, paid_on | amount | (inventory_number, loan_date) -> LOAN |

Окремо про fine_amount. Це похідний атрибут: він повністю визначається датами (ФЗ7). Якщо зберігати його, після будь-якого виправлення дати штраф стане неправильним, і база ніяк про це не попередить. Тому нарахований штраф не зберігається, а обчислюється з дат. Натомість з'являється новий незалежний факт - скільки читач фактично заплатив і коли. Сума оплати може відрізнятися від нарахованої (наприклад, частина штрафу пробачена), тому вона зберігається в окремому відношенні FINE_PAYMENT.

Перевірка 3НФ: у кожному відношенні єдиний детермінант - його ключ, тобто жоден неключовий атрибут не залежить від іншого неключового. Більше того, усі детермінанти є потенційними ключами, тому схема перебуває і в НФБК.

До цієї схеми я додав ще один довідник - GENRE. Формально для 3НФ він не потрібен, бо від назви жанру нічого не залежить. Але так у таблиці book не з'являтимуться різні варіанти написання одного жанру, а новий жанр можна внести ще до першої книги. Про це я писав ще у звіті ЛР1, коли відкладав жанр до цієї роботи.

### 5.1. Від логічної схеми до фізичної

У фізичній схемі природні ключі замінено сурогатними (IDENTITY), а природні ключі залишено з обмеженням UNIQUE там, де це можливо. Причини такі:

- isbn не може бути первинним ключем, бо в старих видань його немає (NULL);
- ПІБ автора, читача чи бібліотекаря в загальному випадку не унікальне, тому author_name, librarian_name замінено на author_id, librarian_id, а читач ідентифікується member_id з унікальним card_number;
- складений ключ (inventory_number, loan_date) незручно переносити в усі дочірні таблиці, тому позика отримала loan_id.

| Логічне відношення (3НФ) | Таблиця в PostgreSQL | Зміни порівняно з ЛР2 |
| --- | --- | --- |
| PUBLISHER | publisher | нова таблиця |
| (довідник) | genre | нова таблиця |
| BOOK | book | publisher, genre замінено на publisher_id, genre_id |
| BOOK_COPY | book_copy | без змін |
| AUTHOR | author | без змін |
| BOOK_AUTHOR | book_author | без змін |
| MEMBER | member | без змін |
| LIBRARIAN | librarian | без змін |
| LOAN | loan | видалено fine_amount |
| FINE_PAYMENT | fine_payment | нова таблиця |

Тобто більша частина таблиць ЛР2 збігається з результатом нормалізації. Це логічно: ER-модель вже розділяла сутності. Відмінності якраз там, де в ЛР2 я свідомо залишив спрощення.

## 6. Аналіз таблиць схеми ЛР2

Тепер про реальну базу. Для кожної таблиці ЛР2 нижче наведено її ФЗ і нормальну форму. Ключ кожної таблиці визначає всі її атрибути, тому в таблиці вказано лише цікаві залежності.

| Таблиця | Функціональні залежності | НФ | Коментар |
| --- | --- | --- | --- |
| author | author_id -> усі атрибути | НФБК | проблем немає |
| book | book_id -> усі атрибути; isbn -> усі атрибути (якщо не NULL) | 3НФ | формально 3НФ, але publisher і genre зберігаються як текст, що повторюється; місто видавництва зберегти нікуди |
| book_author | (book_id, author_id) -> author_order; (book_id, author_order) -> author_id | НФБК | обидва детермінанти - ключі |
| book_copy | copy_id -> усі; inventory_number -> усі | НФБК | проблем немає |
| member | member_id -> усі; card_number -> усі; email -> усі | НФБК | проблем немає |
| librarian | librarian_id -> усі атрибути | НФБК | проблем немає |
| loan | loan_id -> усі; (due_date, return_date) -> fine_amount | 2НФ | транзитивна залежність штрафу від дат |

Найвища нормальна форма всієї схеми визначається найслабшою таблицею, тому схема ЛР2 перебуває в 2НФ. Ключ loan простий, отже часткових залежностей немає і 2НФ виконується. 3НФ порушує ФЗ7: fine_amount залежить від неключових атрибутів due_date і return_date.

### 6.1. Демонстрація проблем на старій схемі

Щоб переконатися, що це не теоретичні міркування, я перевірив проблеми запитами на копії бази зі станом після ЛР3. Зміни виконувались у транзакції з ROLLBACK, тому дані не постраждали.

Надлишковість: назва видавництва КСД і жанр "роман" записані в кількох рядках.

![Повторювані значення в таблиці book](shots/old_redundancy.png)

*Рис. 1. Повторювані значення в таблиці book*

Аномалія оновлення: видавництво змінило назву, бібліотекар оновив її лише в одній книзі. У базі з'явилися дві різні назви одного видавництва, і жодне обмеження цього не помітило.

![Аномалія оновлення в таблиці book](shots/old_update_anomaly.png)

*Рис. 2. Аномалія оновлення в таблиці book*

Аномалія похідного атрибута: строк повернення позики 2 виправили з 17.11 на 20.11. За правилом штраф мав стати 15 грн, але в fine_amount так і залишилося 30.

![Розбіжність fine_amount з правилом розрахунку](shots/old_fine_anomaly.png)

*Рис. 3. Розбіжність fine_amount з правилом розрахунку*

Аномалія вставки в цій схемі теж є, але її неможливо показати запитом, бо для потрібних даних просто немає місця: місто видавництва зберегти нікуди, а новий жанр з'являється тільки разом з першою книгою цього жанру.

## 7. Зміна схеми (ALTER TABLE)

Перебудовувати базу з нуля не потрібно, тому для існуючої бази написано скрипт міграції lab5_migration.sql. Він виконується в одній транзакції, і якщо хоч один крок не вдасться, база залишиться в попередньому стані. Змінено дві таблиці - book і loan - та створено три нові.

### 7.1. Таблиця book

|  | Стовпці |
| --- | --- |
| До (ЛР2) | book_id PK, title, isbn UQ, publish_year, publisher VARCHAR(150), page_count, language, genre VARCHAR(50) |
| Після | book_id PK, title, isbn UQ, publish_year, publisher_id FK -> publisher, genre_id FK -> genre, page_count, language |

Спочатку створюються довідники і заповнюються унікальними значеннями з book:

```sql
CREATE TABLE publisher (
    publisher_id  INTEGER GENERATED BY DEFAULT AS IDENTITY,
    name          VARCHAR(150) NOT NULL,
    city          VARCHAR(100),

    CONSTRAINT pk_publisher PRIMARY KEY (publisher_id),
    CONSTRAINT uq_publisher_name UNIQUE (name)
);

-- переносимо унікальні назви з book
INSERT INTO publisher (name)
SELECT DISTINCT publisher FROM book ORDER BY publisher;

-- місто раніше не зберігалось зовсім, тепер для нього є своє місце
UPDATE publisher SET city = 'Київ'      WHERE name IN ('Дніпро', 'Знання');
UPDATE publisher SET city = 'Харків'    WHERE name IN ('Фоліо', 'КСД');
UPDATE publisher SET city = 'Чернівці'  WHERE name = 'Meridian Czernowitz';
UPDATE publisher SET city = 'Львів'     WHERE name = 'Видавництво Старого Лева';
```

```sql
CREATE TABLE genre (
    genre_id  INTEGER GENERATED BY DEFAULT AS IDENTITY,
    name      VARCHAR(50) NOT NULL,

    CONSTRAINT pk_genre PRIMARY KEY (genre_id),
    CONSTRAINT uq_genre_name UNIQUE (name)
);

INSERT INTO genre (name)
SELECT DISTINCT genre FROM book ORDER BY genre;
```

Потім у book додаються нові стовпці, заповнюються за назвою, стають обов'язковими й отримують зовнішні ключі. Лише після цього старі текстові стовпці видаляються:

```sql
ALTER TABLE book ADD COLUMN publisher_id INTEGER;
ALTER TABLE book ADD COLUMN genre_id     INTEGER;

UPDATE book b SET publisher_id = p.publisher_id
FROM publisher p WHERE p.name = b.publisher;

UPDATE book b SET genre_id = g.genre_id
FROM genre g WHERE g.name = b.genre;

ALTER TABLE book ALTER COLUMN publisher_id SET NOT NULL;
ALTER TABLE book ALTER COLUMN genre_id     SET NOT NULL;

ALTER TABLE book
    ADD CONSTRAINT fk_book_publisher FOREIGN KEY (publisher_id)
        REFERENCES publisher (publisher_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_book_genre FOREIGN KEY (genre_id)
        REFERENCES genre (genre_id) ON DELETE RESTRICT;

ALTER TABLE book DROP COLUMN publisher;
ALTER TABLE book DROP COLUMN genre;
```

### 7.2. Таблиця loan

|  | Стовпці |
| --- | --- |
| До (ЛР2) | loan_id PK, copy_id FK, member_id FK, librarian_id FK, loan_date, due_date, return_date, renewal_count, fine_amount NUMERIC(8,2) |
| Після | loan_id PK, copy_id FK, member_id FK, librarian_id FK, loan_date, due_date, return_date, renewal_count |

Перед видаленням fine_amount уже сплачені штрафи переносяться в нову таблицю fine_payment як платежі, тож жодна сума не губиться:

```sql
CREATE TABLE fine_payment (
    payment_id  INTEGER GENERATED BY DEFAULT AS IDENTITY,
    loan_id     BIGINT       NOT NULL,
    amount      NUMERIC(8,2) NOT NULL,
    paid_on     DATE         NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT pk_fine_payment PRIMARY KEY (payment_id),
    CONSTRAINT fk_fine_payment_loan FOREIGN KEY (loan_id)
        REFERENCES loan (loan_id) ON DELETE RESTRICT,
    CONSTRAINT chk_fine_payment_amount CHECK (amount > 0)
);

-- уже сплачені штрафи переносимо як платежі (платили в день повернення)
INSERT INTO fine_payment (loan_id, amount, paid_on)
SELECT loan_id, fine_amount, return_date
FROM loan
WHERE fine_amount > 0
ORDER BY loan_id;

ALTER TABLE loan DROP CONSTRAINT chk_loan_fine;
ALTER TABLE loan DROP COLUMN fine_amount;
```

Нарахований штраф тепер завжди обчислюється з дат у поданні v_loan_fine. Поруч виводиться і сплачена сума:

```sql
CREATE VIEW v_loan_fine AS
SELECT l.loan_id,
       l.due_date,
       l.return_date,
       GREATEST(COALESCE(l.return_date, CURRENT_DATE) - l.due_date, 0)     AS days_overdue,
       GREATEST(COALESCE(l.return_date, CURRENT_DATE) - l.due_date, 0) * 5 AS fine_accrued,
       COALESCE((SELECT SUM(fp.amount) FROM fine_payment fp
                 WHERE fp.loan_id = l.loan_id), 0)                         AS fine_paid
FROM loan l;
```

Крім міграції, є скрипт lab5_schema.sql, який створює всю схему в 3НФ з нуля (з DROP TABLE на початку) і заповнює її тими самими даними. Повні тексти обох скриптів - у відповідних файлах.

## 8. Перевірка нової схеми

Перевірку виконано в PostgreSQL 16 у такому порядку:

1. відновлено базу після lab2.sql та lab3.sql і застосовано lab5_migration.sql - без помилок;
2. в окремій порожній базі виконано lab5_schema.sql - без помилок;
3. вміст і структуру обох баз порівняно між собою: дані всіх таблиць, список стовпців з типами та всі обмеження збіглися повністю. Отже, міграція та скрипт з нуля дають однакову схему;
4. повторено перевірки аномалій і кілька звітів з ЛР4.

![Кількість рядків у таблицях нової схеми](shots/new_tables.png)

*Рис. 4. Кількість рядків у таблицях нової схеми*

Перейменування видавництва тепер змінює один рядок довідника, і нова назва одразу видна в усіх його книгах:

![Перейменування видавництва в новій схемі](shots/new_update.png)

*Рис. 5. Перейменування видавництва в новій схемі*

Після тієї самої зміни строку позики 2 подання саме перераховує нарахований штраф (15 грн). Сплачені 30 грн залишаються окремим фактом, і розбіжність тепер видно явно, а не приховано в одному стовпці:

![Штраф обчислюється з дат](shots/new_fine.png)

*Рис. 6. Штраф обчислюється з дат*

Новий жанр можна додати без жодної книги, а зовнішні ключі не дають послатися на неіснуюче видавництво чи видалити жанр, який використовується:

![Вставка жанру без книги](shots/new_genre_insert.png)

*Рис. 7. Вставка жанру без книги*

![Робота зовнішніх ключів book](shots/new_fk.png)

*Рис. 8. Робота зовнішніх ключів book*

Звіти з ЛР4 після переписування під нову схему дають ті самі результати, що й раніше: статистика за жанрами збігається з запитом Q4, а штрафи за книгами (425, 45 і 30 грн) - з запитом Q7.

![Статистика за жанрами в новій схемі](shots/new_report_genre.png)

*Рис. 9. Статистика за жанрами в новій схемі*

![Нараховані та сплачені штрафи за книгами](shots/new_report_fines.png)

*Рис. 10. Нараховані та сплачені штрафи за книгами*

## 9. Оновлена ER-діаграма

![ER-діаграма схеми після нормалізації](ER-diagram-lab5.png)

*Рис. 11. ER-діаграма схеми після нормалізації*

Порівняно з ЛР2 на діаграмі з'явилися таблиці publisher, genre та fine_payment. У таблиці book замість текстових полів тепер зовнішні ключі, а в loan більше немає стовпця fine_amount.

## Висновки

У роботі проаналізовано схему бази даних бібліотеки. Початковий журнал видачі, який бібліотека вела в Excel, не перебував навіть у 1НФ через повторювану групу авторів. Для нього виписано мінімальний набір із дев'яти функціональних залежностей і показано послідовний перехід до 1НФ, 2НФ і 3НФ з поясненням, яку аномалію усуває кожен крок.

Схема ЛР2 виявилася значно кращою, ніж журнал, але не ідеальною. Таблиця loan перебувала лише в 2НФ через похідний стовпець fine_amount, а в таблиці book текстові поля publisher і genre дублювались і допускали аномалії оновлення. Ці проблеми виправлено міграцією з ALTER TABLE: додано довідники видавництв і жанрів, а сплачені штрафи винесено в окрему таблицю.

Найважливіше, що я зрозумів у цій роботі: похідні дані небезпечні не тим, що займають місце, а тим, що можуть тихо розійтися з даними, з яких вони обчислені. Після нормалізації всі таблиці перебувають у 3НФ (і навіть у НФБК), дані після міграції повністю збігаються з даними, створеними з нуля, а звіти з ЛР4 дають ті самі результати.
