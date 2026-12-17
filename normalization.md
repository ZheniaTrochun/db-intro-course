<div align="center">

Міністерство освіти і науки України  
Національний технічний університет України  
«Київський політехнічний інститут імені Ігоря Сікорського»  
Факультет інформатики та обчислювальної техніки  
Кафедра обчислювальної техніки

<br>

# Лабораторна робота №5  
## з дисципліни «Бази даних»  
### на тему: «Нормалізація бази даних»

</div>

| | |
| :--- | :--- |
| **Виконав:** | студент групи ІМ-55, Зазуля В.І. |
| **Перевірив:** | Хмельницький А.А. |
| **Рік:** | Київ 2026 |

---

## 1. Аналіз вихідної схеми бази даних (ЛР №2)

Вихідна реляційна схема кіноплатформи з лабораторної роботи №2 складалася з **9 таблиць**:
`"user"`, `movie`, `genre`, `person`, `rating`, `user_movie_status`, `movie_genre`, `movie_director`, `movie_actor`.

Під час детального аудиту структури та зразкових даних було виявлено такі проблеми та потенційні аномалії:

1. **Неатомарний атрибут у таблиці `person` (порушення суворої 1NF):**
   - Стовпець `full_name` зберігає складене значення (`'Christopher Nolan'`, `'Leonardo DiCaprio'`, `'Bong Joon Ho'`), об'єднуючи ім'я та прізвище в одному полі.
   - **Аномалії:** неможливо коректно сортувати персоналій за прізвищем або шукати окремо за ім'ям/прізвищем без парсингу рядків, а також зростає ризик дублювання записів через різний порядок слів.
2. **Повторювані строкові літерали статусу в `user_movie_status` (аномалія оновлення / ризик транзитивної залежності у 3NF):**
   - Стовпець `status VARCHAR(50)` зберігає захардкоджені значення `'WATCH_LATER'` і `'WATCHED'`, обмежені лише `CHECK`.
   - **Аномалії:** при перейменуванні статусу або додаванні опису/локалізованої назви статусу (`label`) виникає **аномалія оновлення** (необхідно змінювати тисячі рядків у `user_movie_status`) та **транзитивна залежність** `status_id -> status_code -> status_label`, що порушує **3NF**; додати новий статус без зміни DDL (`ALTER TABLE ... DROP/ADD CONSTRAINT`) неможливо (**аномалія вставки**).
3. **Структурне дублювання зв'язуючих таблиць `movie_director` та `movie_actor`:**
   - Обидві таблиці мають повністю ідентичну структуру `(movie_id, person_id)` і відрізняються лише семантикою ролі.
   - **Аномалії:** при появі нової ролі у кіновиробництві (наприклад, сценарист `WRITER`, продюсер `PRODUCER`, композитор `COMPOSER`) довелося б створювати нову таблицю для кожної ролі, дублюючи логіку та запити.

---

## 2. Функціональні залежності (ФЗ) початкової схеми

Нижче наведено повний і мінімальний набір нетривіальних функціональних залежностей для кожної з 9 таблиць початкової схеми:

| № | Таблиця | Первинний / кандидатні ключі | Мінімальний набір функціональних залежностей (ФЗ) |
| :-: | :--- | :--- | :--- |
| 1 | `"user"` | PK: `user_id`; CK: `username`, `email` | `user_id -> {username, email, password_hash, registration_date}`<br>`username -> {user_id, email, password_hash, registration_date}`<br>`email -> {user_id, username, password_hash, registration_date}` |
| 2 | `movie` | PK: `movie_id` | `movie_id -> {title, release_year, duration_minutes, synopsis, poster_url}` |
| 3 | `genre` | PK: `genre_id`; CK: `name` | `genre_id -> name`<br>`name -> genre_id` |
| 4 | `person` | PK: `person_id` | `person_id -> full_name` *(атрибут `full_name` є складеним: `{first_name, last_name}`)* |
| 5 | `rating` | PK: `rating_id`; CK: `(user_id, movie_id)` | `rating_id -> {user_id, movie_id, score, rated_at}`<br>`(user_id, movie_id) -> {rating_id, score, rated_at}` |
| 6 | `user_movie_status` | PK: `status_id`; CK: `(user_id, movie_id)` | `status_id -> {user_id, movie_id, status, updated_at}`<br>`(user_id, movie_id) -> {status_id, status, updated_at}`<br>*(при розширенні метаданими статусу: `status -> label`, що створює транзитивну ФЗ `status_id -> status -> label`)* |
| 7 | `movie_genre` | PK: `(movie_id, genre_id)` | Лише тривіальні ФЗ (усі атрибути входять до первинного ключа) |
| 8 | `movie_director` | PK: `(movie_id, person_id)` | Лише тривіальні ФЗ (дублює структуру `movie_actor`) |
| 9 | `movie_actor` | PK: `(movie_id, person_id)` | Лише тривіальні ФЗ (дублює структуру `movie_director`) |

---

## 3. Оцінка найвищої нормальної форми початкової схеми

| Таблиця | 1NF | 2NF | 3NF | Поточна найвища НФ та пояснення |
| :--- | :-: | :-: | :-: | :--- |
| `"user"` | Так | Так | Так | **3NF (BCNF)** — усі атрибути атомарні, кожна детермінанта є суперключем. |
| `movie` | Так | Так | Так | **3NF (BCNF)** — усі неключові атрибути залежать лише від `movie_id`. |
| `genre` | Так | Так | Так | **3NF (BCNF)** — `genre_id` та `name` є взаємно унікальними ключами. |
| `person` | **Ні (суворо)** | — | — | **0NF / формально 1NF** — `full_name` є складеним (неатомарним) атрибутом. |
| `rating` | Так | Так | Так | **3NF (BCNF)** — часткових і транзитивних залежностей немає. |
| `user_movie_status` | Так | Так | **Ризик порушення** | **2NF (при додаванні атрибутів статусу — порушення 3NF)** — повторювані строкові літерали статусів, аномалії вставки й оновлення. |
| `movie_genre` | Так | Так | Так | **3NF (BCNF)** — чиста зв'язуюча таблиця M:N. |
| `movie_director` / `movie_actor` | Так | Так | Так | **3NF**, але наявне **структурне дублювання** двох ідентичних таблиць замість однієї нормалізованої сутності ролей. |

**Загальний висновок по початковій схемі:** через неатомарний атрибут `person.full_name` початкова схема **не відповідає суворій 1NF**, а через ненормалізоване збереження статусів перегляду в `user_movie_status` і дублювання таблиць ролей (`movie_director`, `movie_actor`) містить аномалії вставки й оновлення.

---

## 4. Покрокова нормалізація (1NF -> 2NF -> 3NF)

### Етап 1: Приведення до першої нормальної форми (1NF)

**Правило 1NF:** кожен стовпець має містити лише атомарні (неподільні) значення; повторювані групи відсутні.

- **Проблема:** `person(person_id, full_name)` зберігає ім'я та прізвище в одному полі.
- **Рішення:** декомпозувати `full_name` на два атомарні стовпці — `first_name` та `last_name`.

**До (0NF):**
- `person(`**`person_id`**`, full_name)`

**Після (1NF):**
- `person(`**`person_id`**`, first_name, last_name)`
- ФЗ: `person_id -> {first_name, last_name}`

Усі інші таблиці (`"user"`, `movie`, `genre`, `rating`, `user_movie_status`, `movie_genre`, `movie_director`, `movie_actor`) також перевірено: жоден стовпець не містить списків, масивів чи повторюваних груп. Схема досягла **1NF**.

---

### Етап 2: Приведення до другої нормальної форми (2NF)

**Правило 2NF:** таблиця знаходиться в 1NF, і жоден неключовий атрибут не залежить частково від частини складеного первинного ключа.

- **Аналіз таблиць зі складеними ключами:**
  - `movie_genre(`**`movie_id, genre_id`**`)` — неключові атрибути відсутні (часткових залежностей немає).
  - Уніфікація `movie_director` та `movie_actor` в єдину таблицю участі персоналій у фільмах:
    якби ми об'єднали все в одну таблицю `movie_person_raw(movie_id, person_id, role_id, movie_title, person_first_name, role_name)` зі складеним ключем `(movie_id, person_id, role_id)`, то виникли б **часткові залежності**:
    - `movie_id -> movie_title` (залежить лише від частини ключа `movie_id`);
    - `person_id -> {first_name, last_name}` (залежить лише від частини ключа `person_id`);
    - `role_id -> role_name` (залежить лише від частини ключа `role_id`).
- **Рішення (декомпозиція у 2NF):**
  - Залишаємо в `movie_person` лише складений ключ `(`**`movie_id, person_id, role_id`**`)` (усі три стовпці є FK).
  - Окремо виносимо довідник `credit_role(`**`role_id`**`, name)` з ФЗ `role_id -> name`, `name -> role_id`.
  - Дані про фільми залишаються в `movie`, а про людей — у `person`.

**Проміжний стан (2NF):**
- `person(`**`person_id`**`, first_name, last_name)`
- `credit_role(`**`role_id`**`, name)`
- `movie_person(`**`movie_id, person_id, role_id`**`)` *(замість `movie_director` і `movie_actor`)*
- `user_movie_status(`**`status_id`**`, user_id, movie_id, status_code, status_label, updated_at)` *(ще має транзитивну залежність — виправляється на етапі 3NF)*

---

### Етап 3: Приведення до третьої нормальної форми (3NF / BCNF)

**Правило 3NF:** таблиця знаходиться в 2NF, і жоден неключовий атрибут не залежить транзитивно від первинного ключа (тобто не залежить від іншого неключового атрибута).

- **Проблема:** у `user_movie_status` зберігається код статусу (`'WATCH_LATER'`, `'WATCHED'`), а будь-яка метаінформація про статус (наприклад, `label` — `'Подивитися пізніше'`, `'Переглянуто'`) утворює транзитивну залежність:
  `status_id -> status_code -> label` (також `(user_id, movie_id) -> status_code -> label`).
- **Рішення (декомпозиція у 3NF):**
  - Виносимо статуси в окремий довідник:
    `watch_status(`**`watch_status_id`**`, code, label)`
    - ФЗ: `watch_status_id -> {code, label}`, `code -> {watch_status_id, label}`.
  - У таблиці `user_movie_status` замінюємо строковий стовпець `status` на зовнішній ключ `watch_status_id`:
    `user_movie_status(`**`status_id`**`, user_id, movie_id, watch_status_id, updated_at)`
    - ФЗ: `status_id -> {user_id, movie_id, watch_status_id, updated_at}`, `(user_id, movie_id) -> {status_id, watch_status_id, updated_at}`.

**Результат:** кожна з 10 фінальних таблиць перебуває у **3NF та BCNF** (кожна нетривіальна ФЗ має детермінантою суперключ). Аномалії вставки, оновлення та видалення повністю усунено.

---

## 5. Команди `ALTER TABLE` для перетворення початкової схеми

Нижче наведено SQL-інструкції `ALTER TABLE`, які демонструють трансформацію змінених таблиць початкової схеми (ЛР №2) у нормалізовану 3NF-схему:

### 5.1. Таблиця `person` (розбиття `full_name` на `first_name` і `last_name`)
```sql
ALTER TABLE person
    ADD COLUMN first_name VARCHAR(120),
    ADD COLUMN last_name VARCHAR(120);

UPDATE person
SET
    first_name = split_part(full_name, ' ', 1),
    last_name  = regexp_replace(full_name, '^\S+\s+', '');

ALTER TABLE person
    ALTER COLUMN first_name SET NOT NULL,
    ALTER COLUMN last_name SET NOT NULL,
    DROP COLUMN full_name;
```

### 5.2. Таблиця `user_movie_status` (перехід на довідник `watch_status`)
```sql
CREATE TABLE watch_status (
    watch_status_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    label VARCHAR(100) NOT NULL
);

INSERT INTO watch_status (code, label) VALUES
('WATCH_LATER', 'Подивитися пізніше'),
('WATCHED', 'Переглянуто');

ALTER TABLE user_movie_status
    ADD COLUMN watch_status_id INT;

UPDATE user_movie_status ums
SET watch_status_id = ws.watch_status_id
FROM watch_status ws
WHERE ums.status = ws.code;

ALTER TABLE user_movie_status
    ALTER COLUMN watch_status_id SET NOT NULL,
    ADD CONSTRAINT fk_user_movie_status_watch_status
        FOREIGN KEY (watch_status_id) REFERENCES watch_status(watch_status_id) ON DELETE RESTRICT,
    DROP COLUMN status;
```

### 5.3. Заміна `movie_director` та `movie_actor` на `credit_role` + `movie_person`
```sql
CREATE TABLE credit_role (
    role_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO credit_role (name) VALUES ('DIRECTOR'), ('ACTOR');

CREATE TABLE movie_person (
    movie_id UUID NOT NULL REFERENCES movie(movie_id) ON DELETE CASCADE,
    person_id INT NOT NULL REFERENCES person(person_id) ON DELETE CASCADE,
    role_id INT NOT NULL REFERENCES credit_role(role_id) ON DELETE RESTRICT,
    PRIMARY KEY (movie_id, person_id, role_id)
);

INSERT INTO movie_person (movie_id, person_id, role_id)
SELECT md.movie_id, md.person_id, cr.role_id
FROM movie_director md
JOIN credit_role cr ON cr.name = 'DIRECTOR';

INSERT INTO movie_person (movie_id, person_id, role_id)
SELECT ma.movie_id, ma.person_id, cr.role_id
FROM movie_actor ma
JOIN credit_role cr ON cr.name = 'ACTOR';

DROP TABLE movie_director;
DROP TABLE movie_actor;
```

Повний DDL-скрипт із `DROP TABLE`, `CREATE TABLE` для всіх 10 таблиць у 3NF, перезавантаженням тестових даних та перевірочними запитами наведено у файлі [`lab5.sql`](./lab5.sql).

---

## 6. Оновлена ER-діаграма (3NF / BCNF)

Оновлену діаграму експортовано у файл [`ERD diagram lab5.png`](./ERD%20diagram%20lab5.png):

![Оновлена ER-діаграма (3NF / BCNF)](./ERD%20diagram%20lab5.png)

Також схема у текстовому форматі Mermaid:

```mermaid
erDiagram
    USER ||--o{ RATING : "gives"
    USER ||--o{ USER_MOVIE_STATUS : "tracks"
    MOVIE ||--o{ RATING : "receives"
    MOVIE ||--o{ USER_MOVIE_STATUS : "tracked in"
    WATCH_STATUS ||--o{ USER_MOVIE_STATUS : "defines"
    MOVIE ||--|{ MOVIE_GENRE : "has"
    GENRE ||--o{ MOVIE_GENRE : "categorizes"
    MOVIE ||--o{ MOVIE_PERSON : "credits"
    PERSON ||--o{ MOVIE_PERSON : "participates"
    CREDIT_ROLE ||--o{ MOVIE_PERSON : "specifies role"

    USER {
        uuid user_id PK
        varchar username UK
        varchar email UK
        varchar password_hash
        timestamp registration_date
    }
    MOVIE {
        uuid movie_id PK
        varchar title
        smallint release_year
        smallint duration_minutes
        text synopsis
        varchar poster_url
    }
    GENRE {
        int genre_id PK
        varchar name UK
    }
    PERSON {
        int person_id PK
        varchar first_name
        varchar last_name
    }
    CREDIT_ROLE {
        int role_id PK
        varchar name UK
    }
    WATCH_STATUS {
        int watch_status_id PK
        varchar code UK
        varchar label
    }
    RATING {
        bigint rating_id PK
        uuid user_id FK
        uuid movie_id FK
        smallint score
        timestamp rated_at
    }
    USER_MOVIE_STATUS {
        bigint status_id PK
        uuid user_id FK
        uuid movie_id FK
        int watch_status_id FK
        timestamp updated_at
    }
    MOVIE_GENRE {
        uuid movie_id PK,FK
        int genre_id PK,FK
    }
    MOVIE_PERSON {
        uuid movie_id PK,FK
        int person_id PK,FK
        int role_id PK,FK
    }
```

---

## 7. Перевірка та висновки

Після виконання скрипту [`lab5.sql`](./lab5.sql) у PostgreSQL (pgAdmin):
- Створено 10 нормалізованих таблиць із коректними первинними, зовнішніми та унікальними ключами й обмеженнями `CHECK` / `ON DELETE CASCADE` / `ON DELETE RESTRICT`.
- Перезавантажено тестові дані з попередніх лабораторних робіт (5 користувачів, 5 фільмів, 4 жанри, 7 персоналій, 2 ролі, 2 статуси, 5 оцінок, 5 статусів перегляду, 5 зв'язків фільм-жанр, 9 зв'язків фільм-персона-роль).
- Перевірочні `SELECT`-запити з об'єднанням `movie_person -> person -> credit_role` та `user_movie_status -> watch_status` відпрацювали без помилок і підтвердили цілісність даних.

**Підсумок:** база даних кіноплатформи приведена до **3NF (та BCNF)** — усунено неатомарність атрибута `full_name`, винесено повторювані строкові статуси у довідник `watch_status` та уніфіковано дублюючі таблиці `movie_director` і `movie_actor` через довідник `credit_role` і зв'язуючу таблицю `movie_person`.
