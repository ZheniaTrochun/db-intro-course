# Лабораторна робота 5: нормалізація (частина Даші)

Автор: Даша
SQL-скрипт: [dasha_ddl.sql](dasha_ddl.sql) (вивід виконання: [dasha_output.txt](dasha_output.txt))
ER-діаграма після нормалізації: [erd_dasha.png](erd_dasha.png)

Частина Даші охоплює каталог і розклад кінотеатру: фільми, жанри, зали і сеанси. Для аналізу взято "погану" версію цих даних, де все зібрано в одну таблицю `screenings_flat`, і показано, як з неї крок за кроком виходять таблиці робочої схеми з лабораторної 2.

---

## 1. Початкова таблиця `screenings_flat`

```sql
CREATE TABLE screenings_flat (
    screening_id INTEGER PRIMARY KEY,
    start_time   TIMESTAMP NOT NULL,
    base_price   NUMERIC(8, 2) NOT NULL,
    movie_title  VARCHAR(200) NOT NULL,
    duration_min INTEGER NOT NULL,
    age_rating   VARCHAR(3) NOT NULL,
    genres       VARCHAR(200) NOT NULL,   -- список жанрів через кому
    hall_name    VARCHAR(50) NOT NULL,
    hall_type    VARCHAR(20) NOT NULL
);
```

| screening_id | start_time | base_price | movie_title | duration_min | age_rating | genres | hall_name | hall_type |
|---|---|---|---|---|---|---|---|---|
| 1 | 2026-12-15 10:00 | 150.00 | Інтерстеллар | 169 | 12+ | Фантастика, Пригоди | Зал 1 | standard |
| 2 | 2026-12-15 14:00 | 160.00 | Початок | 148 | 12+ | Фантастика, Драма | Зал 1 | standard |
| 3 | 2026-12-15 11:00 | 180.00 | 1+1 | 112 | 16+ | Комедія, Драма | Зал IMAX | imax |
| 4 | 2026-12-15 15:00 | 140.00 | Таємниця Коко | 105 | 0+ | Пригоди, Анімація | Зал IMAX | imax |
| 5 | 2026-12-16 18:00 | 250.00 | Інтерстеллар | 169 | 12+ | Фантастика, Пригоди | VIP-зал | vip |

**Припущення предметної області:**
- назва фільму однозначно визначає фільм (у прокаті немає двох фільмів з однаковою назвою);
- назва залу унікальна;
- в одному залі в один і той самий час може початися лише один сеанс;
- жанри належать фільму, а не конкретному сеансу.

### Аномалії

- **Оновлення.** Тривалість, рейтинг і жанри "Інтерстеллара" записані у двох рядках (сеанси 1 і 5). Якщо змінити тривалість лише в одному рядку, дані стануть суперечливими. Те саме з типом залу: "Зал 1" і його тип повторюються в кожному сеансі цього залу.
- **Вставка.** Неможливо додати новий фільм, зал або жанр, поки для нього немає жодного сеансу, бо `screening_id` є первинним ключем і не може бути порожнім.
- **Видалення.** Якщо видалити сеанс 3, з бази зникне вся інформація про фільм "1+1" (тривалість, рейтинг) і про жанр "Комедія", бо вони ніде більше не зберігаються.
- **Неатомарне значення.** Щоб знайти всі фільми жанру "Драма", доводиться шукати підрядок у тексті (`genres LIKE '%Драма%'`), а помилка в написанні ("драма", "Драмa") робить пошук неточним.

---

## 2. Функціональні залежності початкової таблиці

Мінімальний набір ФЗ (у кожній лівій частині немає зайвих атрибутів, жодна залежність не виводиться з інших):

| № | Функціональна залежність | Пояснення |
|---|---|---|
| ФЗ1 | `screening_id -> start_time` | номер сеансу визначає час початку |
| ФЗ2 | `screening_id -> base_price` | і ціну сеансу |
| ФЗ3 | `screening_id -> movie_title` | і фільм, який показують |
| ФЗ4 | `screening_id -> hall_name` | і зал |
| ФЗ5 | `movie_title -> duration_min` | тривалість залежить від фільму |
| ФЗ6 | `movie_title -> age_rating` | віковий рейтинг залежить від фільму |
| ФЗ7 | `movie_title -> genres` | список жанрів залежить від фільму |
| ФЗ8 | `hall_name -> hall_type` | тип залу залежить від залу |
| ФЗ9 | `hall_name, start_time -> screening_id` | у залі в один час лише один сеанс |

Залежності `screening_id -> duration_min`, `screening_id -> hall_type` тощо теж виконуються, але вони **транзитивні** (виводяться з ФЗ3 + ФЗ5, ФЗ4 + ФЗ8), тому до мінімального набору не входять.

**Потенційні ключі:** `{screening_id}` і `{hall_name, start_time}` (з ФЗ9 через ФЗ1-ФЗ4 визначаються всі атрибути). Первинний ключ: `screening_id`.

**Ключові атрибути:** `screening_id`, `hall_name`, `start_time`. Решта атрибутів неключові.

---

## 3. Нормальна форма початкової таблиці

Таблиця **не перебуває навіть у 1НФ** (ненормалізована форма): стовпець `genres` містить кілька значень в одній клітинці (`'Фантастика, Пригоди'`), тобто атрибут не атомарний.

Крім того, навіть якби жанрів не було, таблиця не була б у 3НФ через **транзитивні залежності** неключових атрибутів від інших неключових:
- `screening_id -> movie_title -> duration_min, age_rating`
- `screening_id -> hall_name -> hall_type`

---

## 4. Крок 1: перехід до 1НФ

**Що робимо:** розбиваємо список жанрів так, щоб у кожній клітинці було одне значення. Кожен сеанс тепер займає стільки рядків, скільки жанрів має його фільм.

**Таблиця `screenings_1nf`**
Ключ: `(screening_id, genre)` (альтернативний ключ: `(hall_name, start_time, genre)`).

| <u>screening_id</u> | <u>genre</u> | start_time | base_price | movie_title | duration_min | age_rating | hall_name | hall_type |
|---|---|---|---|---|---|---|---|---|
| 1 | Фантастика | 2026-12-15 10:00 | 150.00 | Інтерстеллар | 169 | 12+ | Зал 1 | standard |
| 1 | Пригоди | 2026-12-15 10:00 | 150.00 | Інтерстеллар | 169 | 12+ | Зал 1 | standard |
| 2 | Фантастика | 2026-12-15 14:00 | 160.00 | Початок | 148 | 12+ | Зал 1 | standard |
| 2 | Драма | 2026-12-15 14:00 | 160.00 | Початок | 148 | 12+ | Зал 1 | standard |
| 3 | Комедія | 2026-12-15 11:00 | 180.00 | 1+1 | 112 | 16+ | Зал IMAX | imax |
| 3 | Драма | 2026-12-15 11:00 | 180.00 | 1+1 | 112 | 16+ | Зал IMAX | imax |
| 4 | Пригоди | 2026-12-15 15:00 | 140.00 | Таємниця Коко | 105 | 0+ | Зал IMAX | imax |
| 4 | Анімація | 2026-12-15 15:00 | 140.00 | Таємниця Коко | 105 | 0+ | Зал IMAX | imax |
| 5 | Фантастика | 2026-12-16 18:00 | 250.00 | Інтерстеллар | 169 | 12+ | VIP-зал | vip |
| 5 | Пригоди | 2026-12-16 18:00 | 250.00 | Інтерстеллар | 169 | 12+ | VIP-зал | vip |

**Чому це 1НФ:** усі значення атомарні, повторюваних груп немає.

**Чому ще не 2НФ:** первинний ключ складений `(screening_id, genre)`, а більшість неключових атрибутів залежать **лише від частини ключа**:
- `screening_id -> start_time, base_price, movie_title, hall_name` (часткова залежність від `screening_id`);
- через це ж `duration_min`, `age_rating`, `hall_type` теж не залежать від `genre`.

Наслідок видно в таблиці: дані сеансу тепер дублюються ще більше (кожен сеанс записаний двічі).

---

## 5. Крок 2: перехід до 2НФ

**Що робимо:** виносимо атрибути, що залежать лише від `screening_id`, в окрему таблицю з ключем `screening_id`. Жанри залишаємо в окремій таблиці.

Жанри визначаються фільмом, а не сеансом (фільм "Інтерстеллар" має ті самі жанри на кожному сеансі). Тому таблицю жанрів будуємо за ключем `(movie_title, genre)`, а не `(screening_id, genre)`: інакше жанри фільму повторювались би для кожного його сеансу. Декомпозиція без втрат: `movie_title` є в обох таблицях, і з'єднання за ним відновлює `screenings_1nf`.

**Таблиця `screenings_2nf`**, ключ `screening_id`:

| <u>screening_id</u> | start_time | base_price | movie_title | duration_min | age_rating | hall_name | hall_type |
|---|---|---|---|---|---|---|---|
| 1 | 2026-12-15 10:00 | 150.00 | Інтерстеллар | 169 | 12+ | Зал 1 | standard |
| 2 | 2026-12-15 14:00 | 160.00 | Початок | 148 | 12+ | Зал 1 | standard |
| 3 | 2026-12-15 11:00 | 180.00 | 1+1 | 112 | 16+ | Зал IMAX | imax |
| 4 | 2026-12-15 15:00 | 140.00 | Таємниця Коко | 105 | 0+ | Зал IMAX | imax |
| 5 | 2026-12-16 18:00 | 250.00 | Інтерстеллар | 169 | 12+ | VIP-зал | vip |

**Таблиця `movie_genres_2nf`**, ключ `(movie_title, genre)`:

| <u>movie_title</u> | <u>genre</u> |
|---|---|
| Інтерстеллар | Фантастика |
| Інтерстеллар | Пригоди |
| Початок | Фантастика |
| Початок | Драма |
| 1+1 | Комедія |
| 1+1 | Драма |
| Таємниця Коко | Пригоди |
| Таємниця Коко | Анімація |

**Чому це 2НФ:** у `screenings_2nf` ключ простий (один атрибут), тому часткових залежностей бути не може. У `movie_genres_2nf` усі атрибути входять до ключа, неключових атрибутів немає.

**Чому ще не 3НФ:** у `screenings_2nf` залишились транзитивні залежності:
- `screening_id -> movie_title -> duration_min, age_rating`
- `screening_id -> hall_name -> hall_type`

Аномалія оновлення ще є: тривалість "Інтерстеллара" і тип "Залу 1" записані двічі.

---

## 6. Крок 3: перехід до 3НФ

**Що робимо:** виносимо атрибути, що залежать від `movie_title`, у таблицю фільмів, а атрибути, що залежать від `hall_name`, у таблицю залів. У сеансі залишаємо лише посилання (зовнішні ключі).

**`movies_3nf`**, ключ `movie_title`:

| <u>movie_title</u> | duration_min | age_rating |
|---|---|---|
| 1+1 | 112 | 16+ |
| Інтерстеллар | 169 | 12+ |
| Початок | 148 | 12+ |
| Таємниця Коко | 105 | 0+ |

**`halls_3nf`**, ключ `hall_name`:

| <u>hall_name</u> | hall_type |
|---|---|
| VIP-зал | vip |
| Зал 1 | standard |
| Зал IMAX | imax |

**`screenings_3nf`**, ключ `screening_id`, `movie_title` -> `movies_3nf`, `hall_name` -> `halls_3nf`, унікальна пара `(hall_name, start_time)`:

| <u>screening_id</u> | start_time | base_price | movie_title (FK) | hall_name (FK) |
|---|---|---|---|---|
| 1 | 2026-12-15 10:00 | 150.00 | Інтерстеллар | Зал 1 |
| 2 | 2026-12-15 14:00 | 160.00 | Початок | Зал 1 |
| 3 | 2026-12-15 11:00 | 180.00 | 1+1 | Зал IMAX |
| 4 | 2026-12-15 15:00 | 140.00 | Таємниця Коко | Зал IMAX |
| 5 | 2026-12-16 18:00 | 250.00 | Інтерстеллар | VIP-зал |

**`movie_genres_3nf`** = `movie_genres_2nf` (без змін), `movie_title` -> `movies_3nf`.

**Чому це 3НФ:** у кожній таблиці кожен неключовий атрибут залежить тільки від ключа, і від нього безпосередньо:
- `movies_3nf`: `movie_title -> duration_min, age_rating`;
- `halls_3nf`: `hall_name -> hall_type`;
- `screenings_3nf`: `screening_id -> start_time, base_price, movie_title, hall_name` і `hall_name, start_time -> screening_id` (ліва частина - потенційний ключ, тож це не порушення);
- `movie_genres_3nf`: неключових атрибутів немає.

Транзитивних залежностей не залишилось. Ліві частини всіх ФЗ є потенційними ключами, тому таблиці перебувають навіть у **НФБК** (нормальній формі Бойса-Кодда).

---

## 7. Фінальний дизайн: сурогатні ключі і довідник жанрів

Перед реалізацією в PostgreSQL зроблено ще два покращення, які не змінюють нормальну форму:

1. **Сурогатні ключі** `movie_id`, `hall_id` (`SERIAL`) замість назв. Назву фільму або залу можна виправити, не оновлюючи всі сеанси; з'являється можливість мати два фільми з однаковою назвою (наприклад, оригінал і ремейк); зовнішні ключі стають короткими числами.
2. **Довідник жанрів** `genres (genre_id, name UNIQUE)`. Назва жанру зберігається один раз, тому неможливі різні варіанти написання, а новий жанр можна додати ще до появи фільмів цього жанру.

Отримані таблиці збігаються з робочою схемою лабораторної 2 (частина каталогу і розкладу):

| Таблиця | Ключ | Зовнішні ключі | Залежності |
|---|---|---|---|
| `genres` | `genre_id` | - | `genre_id -> name`, `name -> genre_id` |
| `movies` | `movie_id` | - | `movie_id -> title, duration_min, age_rating` |
| `movie_genres` | `(movie_id, genre_id)` | `movie_id`, `genre_id` | неключових атрибутів немає |
| `halls` | `hall_id` | - | `hall_id -> name, hall_type`, `name -> hall_id` |
| `screenings` | `screening_id` | `movie_id`, `hall_id` | `screening_id -> start_time, base_price, movie_id, hall_id`, `hall_id, start_time -> screening_id` |

---

## 8. Зміна таблиці через ALTER TABLE

У скрипті `dasha_ddl.sql` нові таблиці `genres`, `movies`, `movie_genres`, `halls` створюються через `CREATE TABLE` і заповнюються даними з `screenings_flat` (`INSERT ... SELECT`). Сама `screenings_flat` перетворюється на `screenings` командами `ALTER TABLE`:

```sql
-- 1. Додаємо зовнішні ключі замість текстових назв
ALTER TABLE screenings_flat
    ADD COLUMN movie_id INTEGER,
    ADD COLUMN hall_id  INTEGER;

UPDATE screenings_flat f SET movie_id = m.movie_id FROM movies m WHERE m.title = f.movie_title;
UPDATE screenings_flat f SET hall_id  = h.hall_id  FROM halls  h WHERE h.name  = f.hall_name;

-- 2. Видаляємо стовпці, які тепер зберігаються в movies, movie_genres і halls
ALTER TABLE screenings_flat
    DROP COLUMN movie_title,
    DROP COLUMN duration_min,
    DROP COLUMN age_rating,
    DROP COLUMN genres,
    DROP COLUMN hall_name,
    DROP COLUMN hall_type;

-- 3. Додаємо обмеження
ALTER TABLE screenings_flat
    ALTER COLUMN movie_id SET NOT NULL,
    ALTER COLUMN hall_id  SET NOT NULL,
    ADD CONSTRAINT fk_screenings_movie FOREIGN KEY (movie_id) REFERENCES movies (movie_id),
    ADD CONSTRAINT fk_screenings_hall  FOREIGN KEY (hall_id)  REFERENCES halls (hall_id),
    ADD CONSTRAINT chk_base_price CHECK (base_price > 0),
    ADD CONSTRAINT uq_hall_start UNIQUE (hall_id, start_time);

-- 4. Перейменовуємо таблицю і первинний ключ
ALTER TABLE screenings_flat RENAME TO screenings;
ALTER TABLE screenings RENAME CONSTRAINT screenings_flat_pkey TO screenings_pkey;
```

Скрипт виконується в окремій схемі `lab5_dasha`, щоб не зачіпати робочі таблиці лабораторних 2-4. Перевірочний запит у кінці скрипту з'єднує нові таблиці і отримує ті самі 5 рядків, що були в `screenings_flat`: декомпозиція пройшла без втрат.

---

## 9. Фінальний DDL (3НФ)

```sql
CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movies (
    movie_id     SERIAL PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    duration_min INTEGER NOT NULL CHECK (duration_min BETWEEN 30 AND 300),
    age_rating   VARCHAR(3) NOT NULL CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+'))
);

CREATE TABLE movie_genres (
    movie_id INTEGER NOT NULL REFERENCES movies (movie_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES genres (genre_id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE halls (
    hall_id   SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE,
    hall_type VARCHAR(20) NOT NULL DEFAULT 'standard'
              CHECK (hall_type IN ('standard', 'imax', 'vip'))
);

CREATE TABLE screenings (
    screening_id SERIAL PRIMARY KEY,
    movie_id     INTEGER NOT NULL REFERENCES movies (movie_id),
    hall_id      INTEGER NOT NULL REFERENCES halls (hall_id),
    start_time   TIMESTAMP NOT NULL,
    base_price   NUMERIC(8, 2) NOT NULL CHECK (base_price > 0),
    CONSTRAINT uq_hall_start UNIQUE (hall_id, start_time)
);
```

У робочій схемі (`lab-2/01_schema.sql`) таблиця `movies` має ще стовпці `description`, `release_date` і `deleted_at`. Вони теж залежать лише від `movie_id` і не порушують 3НФ.

---

## 10. Як нормалізація усунула аномалії

| Аномалія | До | Після |
|---|---|---|
| Оновлення | Тривалість фільму і тип залу повторювались у кожному сеансі | Кожен факт зберігається один раз: тривалість у `movies`, тип у `halls` |
| Вставка | Не можна додати фільм, зал або жанр без сеансу | Фільм, зал і жанр додаються у свої таблиці незалежно від сеансів |
| Видалення | Видалення сеансу стирало дані про фільм і жанр | Видаляється лише рядок у `screenings`, фільм і жанри залишаються |
| Неатомарні значення | Пошук жанру через `LIKE` по тексту | Жанр - окремий рядок у `movie_genres`, пошук через `JOIN` по ключу |

---

## 11. ER-діаграма після нормалізації

![ER-діаграма частини Даші після нормалізації](erd_dasha.png)

Повна схема бази (разом із частиною Лізи) не змінилась і відповідає ER-діаграмі з лабораторної 1 (файл `erd.png` у лабораторній роботі 1).
