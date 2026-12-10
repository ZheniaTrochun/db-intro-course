# Лабораторна робота 5 — Нормалізація бази даних

## 1. Мета

Проаналізувати схему бази даних кінотеатру з лабораторної роботи 2, визначити функціональні залежності та нормальні форми. Покращити структуру таблиць, зменшити дублювання інформації про сеанси та забезпечити можливість зберігати декілька жанрів одного фільму.

## 2. Початкова схема

PK — первинний ключ, FK — зовнішній ключ, UQ — унікальне обмеження (усі поля в наведених UQ мають NOT NULL).

| Таблиця | Атрибути |
|---|---|
| HALL | HallID (PK), HallName, TotalSeats |
| SEAT | SeatID (PK), HallID (FK), RowNumber, SeatNumber, SeatType |
| CLIENT | ClientID (PK), FullName, Email (UQ), Phone (UQ) |
| MOVIE | MovieID (PK), Title, Genre, ReleaseYear, BasePrice |
| ORDER | OrderID (PK), ClientID (FK), OrderDate |
| TICKET | TicketID (PK), OrderID (FK), MovieID (FK), SeatID (FK), Showtime; UQ (SeatID, Showtime) |
| PAYMENT | PaymentID (PK), OrderID (FK), Amount, PaymentDate, PaymentMethod |

## 3. Функціональні залежності початкової схеми

Нижче наведено мінімальний набір залежностей за ключами та прийнятими правилами предметної області. Запис кількох атрибутів праворуч є скороченням окремих залежностей з одним атрибутом праворуч.

| Таблиця | Функціональні залежності | Кандидат-ключі |
|---|---|---|
| HALL | HallID → HallName, TotalSeats | HallID |
| SEAT | SeatID → HallID, RowNumber, SeatNumber, SeatType | SeatID |
| CLIENT | ClientID → FullName, Email, Phone; Email → ClientID; Phone → ClientID | ClientID; Email; Phone |
| MOVIE | MovieID → Title, Genre, ReleaseYear, BasePrice | MovieID |
| ORDER | OrderID → ClientID, OrderDate | OrderID |
| TICKET | TicketID → OrderID, MovieID, SeatID, Showtime; (SeatID, Showtime) → TicketID | TicketID; (SeatID, Showtime) |
| PAYMENT | PaymentID → OrderID, Amount, PaymentDate, PaymentMethod | PaymentID |

Інші залежності від альтернативних ключів CLIENT і TICKET виводяться з цього набору транзитивно. Наприклад, Email → ClientID → FullName. Це не порушує 3НФ, оскільки Email і ClientID є кандидат-ключами.

Для SEAT комбінація (HallID, RowNumber, SeatNumber) могла б бути природним кандидат-ключем, якщо за правилами кінотеатру кожна така комбінація унікальна. У початковому та фінальному SQL такого обмеження немає, тому воно не враховане як гарантований ключ. Інші залежності не виводяться лише зі збігу значень у тестових даних.

## 4. Перевірка нормальних форм

| Таблиця | 1НФ | 2НФ | 3НФ | Пояснення |
|---|---|---|---|---|
| HALL | Так | Так | Так | Атрибути залежать від HallID. |
| SEAT | Так | Так | Так | Атрибути залежать від SeatID. Інформація про зал зберігається в HALL. |
| CLIENT | Так | Так | Так | Усі кандидат-ключі прості. Залежностей від неключових атрибутів не встановлено. |
| MOVIE | Так | Так | Так | Один жанр у полі, атрибути залежать від MovieID. |
| ORDER | Так | Так | Так | Дані клієнта зберігаються окремо в CLIENT. |
| TICKET | Так | Так | Так | За прийнятими ФЗ немає часткових залежностей від (SeatID, Showtime) та транзитивних залежностей неключових атрибутів. |
| PAYMENT | Так | Так | Так | Атрибути платежу залежать від PaymentID. |

**1НФ:** усі поля містять окремі значення. FullName використовується як одне повне ім'я, Showtime — як один момент часу.

**2НФ:** не встановлено часткових залежностей неключових атрибутів від кандидат-ключів. Складений кандидат-ключ TICKET — (SeatID, Showtime); окремо SeatID і Showtime не визначають квиток, замовлення чи фільм.

**3НФ:** за наведеними залежностями не встановлено порушень 3НФ. За цим набором ФЗ усі таблиці відповідають також НФБК (BCNF), бо детермінант кожної нетривіальної ФЗ є надключем. Вищі форми, що враховують багатозначні залежності та залежності з'єднання, окремо не досліджувалися.

Початкова схема вже була нормалізована до 3НФ за зазначених припущень, тому штучно створювати порушення нормальних форм не потрібно. Подальші зміни є уточненням моделі предметної області: сеанс стає окремою сутністю, а зв'язок між фільмами та жанрами — багато до багатьох.

## 5. Винесення сеансів в окрему таблицю

### До зміни

TICKET (TicketID PK, OrderID FK, MovieID FK, SeatID FK, Showtime), UQ (SeatID, Showtime).

У квитках на один сеанс повторюються фільм та час показу. Не можна створити сеанс без квитка, а видалення останнього квитка прибирає інформацію про цей показ. Зміна часу показу вимагає зміни всіх відповідних квитків. Це недоліки відсутності окремої сутності сеансу, а не самі по собі доказ порушення 3НФ у TICKET.

### Перетворення

```sql
CREATE TABLE SCREENING (
    ScreeningID SERIAL PRIMARY KEY,
    MovieID INTEGER NOT NULL REFERENCES MOVIE(MovieID),
    HallID INTEGER NOT NULL REFERENCES HALL(HallID),
    Showtime TIMESTAMP NOT NULL,
    UNIQUE (HallID, Showtime)
);

INSERT INTO SCREENING (MovieID, HallID, Showtime)
SELECT DISTINCT t.MovieID, s.HallID, t.Showtime
FROM TICKET t
JOIN SEAT s ON t.SeatID = s.SeatID
ORDER BY t.Showtime;

ALTER TABLE TICKET
ADD COLUMN ScreeningID INTEGER REFERENCES SCREENING(ScreeningID);

UPDATE TICKET t
SET ScreeningID = sc.ScreeningID
FROM SCREENING sc, SEAT s
WHERE t.MovieID = sc.MovieID
  AND t.Showtime = sc.Showtime
  AND t.SeatID = s.SeatID
  AND s.HallID = sc.HallID;

ALTER TABLE TICKET ALTER COLUMN ScreeningID SET NOT NULL;
ALTER TABLE TICKET ADD UNIQUE (SeatID, ScreeningID);
ALTER TABLE TICKET DROP COLUMN MovieID, DROP COLUMN Showtime;
```

### Проміжна схема та результат

Після створення SCREENING і заповнення нового FK, але до видалення старих колонок, існувала проміжна таблиця TICKET (TicketID PK, OrderID FK, MovieID FK, SeatID FK, Showtime, ScreeningID FK). Значення залишалися атомарними (1НФ), але MovieID залежав від ScreeningID — частини нового кандидат-ключа (SeatID, ScreeningID) після встановлення NOT NULL та UNIQUE. Крім того, TicketID → ScreeningID → MovieID. Залишати обидва способи зберігання факту про сеанс було б надлишковим.

Після видалення MovieID і Showtime:

- SCREENING (ScreeningID PK, MovieID FK, HallID FK, Showtime), UQ (HallID, Showtime).
- TICKET (TicketID PK, OrderID FK, SeatID FK, ScreeningID FK), UQ (SeatID, ScreeningID).

Тепер дані сеансу зберігаються в SCREENING, а квиток лише посилається на нього. Часткової залежності MovieID від ScreeningID у TICKET більше немає, як і зазначеної транзитивної залежності. Обидві фінальні таблиці відповідають 1НФ, 2НФ і 3НФ за прийнятими ФЗ.

## 6. Винесення жанрів

### До зміни

MOVIE (MovieID PK, Title, Genre, ReleaseYear, BasePrice).

У початкових даних кожен фільм мав один жанр, тому поле Genre не порушувало 1НФ. Якщо зберігати декілька жанрів списком в одному полі, це порушуватиме атомарність. Окремі таблиці дозволяють уникнути такої проблеми.

### Перетворення

```sql
CREATE TABLE GENRE (
    GenreID SERIAL PRIMARY KEY,
    GenreName VARCHAR(100) UNIQUE NOT NULL
);

INSERT INTO GENRE (GenreName)
SELECT DISTINCT Genre FROM MOVIE;

CREATE TABLE MOVIE_GENRE (
    MovieID INTEGER NOT NULL REFERENCES MOVIE(MovieID),
    GenreID INTEGER NOT NULL REFERENCES GENRE(GenreID),
    PRIMARY KEY (MovieID, GenreID)
);

INSERT INTO MOVIE_GENRE (MovieID, GenreID)
SELECT m.MovieID, g.GenreID
FROM MOVIE m
JOIN GENRE g ON m.Genre = g.GenreName;

ALTER TABLE MOVIE DROP COLUMN Genre;
```

### Пояснення переходу між нормальними формами

Для підтримки кількох жанрів можна уявити проміжну модель MOVIE_WITH_GENRE (MovieID, GenreName, Title, ReleaseYear, BasePrice), де PK — (MovieID, GenreName). Це навчальний приклад, а не таблиця, яка реально створювалась у PostgreSQL.

- 1НФ: один рядок відповідає одному фільму та одному жанру, усі значення атомарні.
- 2НФ: MovieID → Title, ReleaseYear, BasePrice є частковою залежністю від складеного ключа. Виносимо ці поля в MOVIE (MovieID PK, Title, ReleaseYear, BasePrice). Для зв'язків залишаємо (MovieID FK, GenreName) зі складеним PK. Часткових залежностей більше немає.
- 3НФ: у цих таблицях немає встановлених транзитивних залежностей неключових атрибутів. Для окремого довідника жанрів використовуємо GENRE (GenreID PK, GenreName UQ), а назву жанру у зв'язку замінюємо на GenreID.

Фінальні таблиці: MOVIE (MovieID PK, Title, ReleaseYear, BasePrice), GENRE (GenreID PK, GenreName UQ), MOVIE_GENRE (MovieID PK/FK, GenreID PK/FK; складений PK). Зв'язок багато до багатьох реалізовано через MOVIE_GENRE.

## 7. Фінальні функціональні залежності

| Таблиця | Мінімальний набір ФЗ (згрупований запис) | Кандидат-ключі |
|---|---|---|
| HALL | HallID → HallName, TotalSeats | HallID |
| SEAT | SeatID → HallID, RowNumber, SeatNumber, SeatType | SeatID |
| CLIENT | ClientID → FullName, Email, Phone; Email → ClientID; Phone → ClientID | ClientID; Email; Phone |
| MOVIE | MovieID → Title, ReleaseYear, BasePrice | MovieID |
| GENRE | GenreID → GenreName; GenreName → GenreID | GenreID; GenreName |
| MOVIE_GENRE | Нетривіальних ФЗ не встановлено; таблиця складається лише з ключових атрибутів | (MovieID, GenreID) |
| SCREENING | ScreeningID → MovieID, HallID, Showtime; (HallID, Showtime) → ScreeningID | ScreeningID; (HallID, Showtime) |
| ORDER | OrderID → ClientID, OrderDate | OrderID |
| TICKET | TicketID → OrderID, SeatID, ScreeningID; (SeatID, ScreeningID) → TicketID | TicketID; (SeatID, ScreeningID) |
| PAYMENT | PaymentID → OrderID, Amount, PaymentDate, PaymentMethod | PaymentID |

У фінальних таблицях значення атомарні, не встановлено часткових та транзитивних залежностей, що порушують 2НФ або 3НФ. Усі таблиці відповідають 3НФ за вказаних припущень.

## 8. Перевірка результату

Для перевірки відновлення початкових даних TICKET:

```sql
SELECT t.TicketID, t.OrderID, sc.MovieID, t.SeatID, sc.Showtime
FROM TICKET t
JOIN SCREENING sc ON t.ScreeningID = sc.ScreeningID
ORDER BY t.TicketID;
```

Для відновлення початкових даних MOVIE:

```sql
SELECT m.MovieID, m.Title, g.GenreName AS Genre,
       m.ReleaseYear, m.BasePrice
FROM MOVIE m
JOIN MOVIE_GENRE mg ON m.MovieID = mg.MovieID
JOIN GENRE g ON mg.GenreID = g.GenreID
ORDER BY m.MovieID;
```

Запити повернули відповідно 5 і 4 рядки з початковими значеннями. На тестових даних інформацію відновлено без втрат. Якщо додати нові сеанси без квитків або кілька жанрів фільму, нова модель дозволить зберігати більше інформації, ніж стара.

Перевірка відповідності залу місця залу сеансу:

```sql
SELECT t.TicketID
FROM TICKET t
JOIN SEAT s ON t.SeatID = s.SeatID
JOIN SCREENING sc ON t.ScreeningID = sc.ScreeningID
WHERE s.HallID != sc.HallID;
```

Отримано 0 рядків. Перевірка підтверджує коректність наявних даних, але не забороняє майбутні невідповідності. Для автоматичного забезпечення цього правила потрібне додаткове обмеження або тригер. Його у цій роботі не додавали.

Фінальний SQL-скрипт перевірено в pgAdmin: 10 таблиць, TICKET — 5 рядків, SCREENING — 4, GENRE — 4, MOVIE_GENRE — 4. Скрипт призначений для порожньої бази; значення дат замовлень та платежів із DEFAULT CURRENT_TIMESTAMP при повторному створенні тестових даних будуть новими.

## 9. Оновлена схема та SQL

- [ER-діаграма](diagram.png)
- [SQL-скрипт фінальної схеми](lab5.sql)

## Висновок

У ході роботи проаналізовано функціональні залежності та нормальні форми таблиць. Додано SCREENING, GENRE та MOVIE_GENRE, змінено TICKET і MOVIE. Кількість таблиць збільшилася з 7 до 10. Інформація про сеанси та жанри зберігається окремо, а початкові тестові дані можна відновити через JOIN. Фінальна схема відповідає 3НФ за визначеними залежностями.
