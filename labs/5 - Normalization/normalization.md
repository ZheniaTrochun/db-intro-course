# Нормалізація бази даних Shawarmap

## Обсяг перевірки

Перевірено поточну ER-діаграму, вимоги та реалізаційні SQL-скрипти лабораторних 1-2:

- labs/1 - ER Diagram/erDiagram.mmd
- labs/1 - ER Diagram/spec.md
- labs/2 - DDL/create.sql
- labs/2 - DDL/example_data.sql

Специфікація лабораторної 1 залишається описом початкової моделі. Опис нормалізованої схеми для цієї лабораторної наведено в окремому [spec.md](spec.md); його сутності й ключі узгоджені з фінальним DDL.

## Початкова схема та виявлені розбіжності

### `USERS.status` та `USERS.deleted_at`

У початковому SQL CHECK-обмеження вимагає узгоджувати `status` із тим, чи є `deleted_at` NULL:

```sql
(status = 'deleted') = (deleted_at IS NOT NULL)
```

Це не означає, що конкретне значення часу `deleted_at` визначається `status`: для статусу `deleted` можливі різні часові позначки. Однак стан видалення зберігається двічі — в enum та через наявність/відсутність часу — і має підтримуватися узгодженим.

**Рішення:** прибрати обидва поля з `USERS`. Активний акаунт позначається відсутністю запису в `USER_DELETION`, а видалений акаунт — наявністю єдиного запису з часом видалення.

### Поліморфні цілі `PHOTO` та `REPORT`

Таблиця `PHOTO` містить одночасно `venue_id` і `review_id`, причому рівно одне поле повинне бути заповнене. Таблиця `REPORT` містить `review_id`, `comment_id` і `venue_id`.

Такі нульові альтернативні зовнішні ключі не є окремими порушеннями 1NF або 2NF, але ускладнюють залежності і не дозволяють зв'язати ціль з підлеглим видом у повноцінній реляційній структурі.

**Рішення:** прибрати цільові ключі з основних таблиць і створити окремі таблиці зв'язку:

- `PHOTO_VENUE`
- `PHOTO_REVIEW`
- `REPORT_REVIEW`
- `REPORT_COMMENT`
- `REPORT_VENUE`

Кожна таблиця зв'язку має PK/FK лише до `photo_id` або `report_id`, що забезпечує однозначну належність до одного виду цілі.

### Асоціативні таблиці

У DDL назви відрізняються від ER-діаграмми:

| Сутність зв'язку | ER-діаграма | Поточний DDL |
|---|---|---|
| Типи закладів | `VENUE_TYPE_ASSIGNMENT` | `VENUE_VENUE_TYPE` |
| Особливості закладів | `VENUE_FEATURE` | `VENUE_FEATURE` |
| Обране | `USER_FAVORITE` | `FAVORITE` |

Зв'язки в усіх варіантах формально моделюють M:N, але назви слід узгодити в усіх артефактах лабораторних робіт.

### Відсутні у DDL обмеження унікальності

Обмеження з вимог відсутні в поточному SQL:

- `REVIEW(venue_id, user_id)` має бути унікальною парою.
- `WORKING_HOURS(venue_id, weekday)` має бути унікальною парою.
- `PROMOTION_STAT(promotion_id, stat_date)` має бути унікальною парою.

У [create.sql](../../2%20-%20DDL/create.sql) відсутні відповідні `UNIQUE`-обмеження.

У вимогах також зазначено, що кліків не може бути більше ніж показів, але поточна перевірка в [create.sql](../../2%20-%20DDL/create.sql) перевіряє лише невід'ємність обох значень.

## Функціональні залежності початкової схеми

Нижче наведено залежності, що випливають із первинних ключів та `UNIQUE`-обмежень у [початковому create.sql](../../2%20-%20DDL/create.sql). Кожний запис `ключ -> атрибути` є скороченням набору залежностей до окремих атрибутів. Для таблиць із композитним ключем наведено залежність від усього ключа. Зв'язки, яких вимагає предметна область, але які початковий DDL не закріплює унікальністю, перелічено окремо.

| Таблиця (початкова) | Ключ | Функціональна залежність |
|---|---|---|
| `USERS` | `user_id` PK | `user_id -> email, pass_hash, display_name, avatar_url, role, status, created_at, deleted_at` |
| `USERS` | `email` UNIQUE | `email -> user_id` (а отже, транзитивно визначає всі атрибути рядка) |
| `CITY` | `city_id` PK | `city_id -> name, region` |
| `VENUE_TYPE` | `venue_type_id` PK | `venue_type_id -> name` |
| `VENUE_TYPE` | `name` UNIQUE | `name -> venue_type_id` |
| `FEATURE` | `feature_id` PK | `feature_id -> name` |
| `FEATURE` | `name` UNIQUE | `name -> feature_id` |
| `VENUE` | `venue_id` PK | `venue_id -> city_id, created_by, status, name, description, address, latitude, longitude, phone_number, website, created_at` |
| `VENUE_VENUE_TYPE` | `(venue_id, venue_type_id)` PK | `(venue_id, venue_type_id) -> ∅` |
| `VENUE_FEATURE` | `(venue_id, feature_id)` PK | `(venue_id, feature_id) -> ∅` |
| `FAVORITE` | `(user_id, venue_id)` PK | `(user_id, venue_id) -> created_at` |
| `WORKING_HOURS` | `working_hours_id` PK | `working_hours_id -> venue_id, weekday, opens_at, closes_at` |
| `MENU_ITEM` | `menu_item_id` PK | `menu_item_id -> venue_id, name, description, price, is_available` |
| `MODERATION_ACTION` | `moderation_action_id` PK | `moderation_action_id -> venue_id, moderator_id, action, note, created_at` |
| `REVIEW` | `review_id` PK | `review_id -> venue_id, user_id, rating, text, visited_on, status, created_at, updated_at` |
| `VENUE_CLAIM` | `venue_claim_id` PK | `venue_claim_id -> venue_id, claimant_id, contact_info, evidence, status, reviewed_by, reviewed_at, review_note, created_at` |
| `VENUE_STAFF` | `(venue_id, user_id)` PK | `(venue_id, user_id) -> role, added_by, added_at` |
| `PROMOTION` | `promotion_id` PK | `promotion_id -> venue_id, created_by, type, title, description, image_url, starts_at, ends_at, status, reviewed_by, reviewed_at, review_note` |
| `REVIEW_COMMENT` | `review_comment_id` PK | `review_comment_id -> review_id, user_id, parent_comment_id, text, is_official, created_at` |
| `PHOTO` | `photo_id` PK | `photo_id -> venue_id, review_id, uploaded_by, url, created_at` |
| `REPORT` | `report_id` PK | `report_id -> reporter_id, review_id, comment_id, venue_id, reason, status, handled_by, created_at` |
| `PROMOTION_STAT` | `promotion_stat_id` PK | `promotion_stat_id -> promotion_id, stat_date, impressions, clicks` |

У початковому DDL також є такі кандидатні ключі за бізнес-вимогами, які не були реалізовані як `UNIQUE`, отже відповідні залежності не гарантуються самою базою:

```text
(venue_id, user_id) -> REVIEW.review_id
(venue_id, weekday) -> WORKING_HOURS.working_hours_id
(promotion_id, stat_date) -> PROMOTION_STAT.promotion_stat_id
```

Для `USERS` обмеження перевірки зв'язує статус із наявністю `deleted_at`: активний стан вимагає `deleted_at IS NULL`, видалений — `deleted_at IS NOT NULL`. Воно не означає, що конкретне значення часу можна визначити лише зі статусу, але дублює факт стану акаунта у двох полях.

`PHOTO(venue_id, review_id)` та `REPORT(review_id, comment_id, venue_id)` мають взаємовиключні необов'язкові посилання. Це не повторювані групи й саме по собі не порушує 1NF, 2NF чи 3NF: атрибути атомарні, а рядок визначається PK. Недолік — складне забезпечення цілісності та поліморфні цілі, а не класична часткова залежність.

### Надлишковість та аномалії

| Таблиця/правило | Проблема | Можлива аномалія |
|---|---|---|
| `USERS` | Стан видалення задається одночасно `status` і наявністю `deleted_at`. | Один факт треба підтримувати у двох полях; CHECK відхилить суперечливий запис, але не усуває дублювання стану. |
| `PHOTO`, `REPORT` | Кілька nullable FK задають альтернативні типи цілі в одному рядку. | Додавання нового типу цілі вимагає змінювати таблицю та її перевірки; перевірки цілісності складніші за окремі FK. |
| `REVIEW`, `WORKING_HOURS`, `PROMOTION_STAT` | У початковому DDL немає унікальності бізнес-пар. | Можуть з'явитися повторні відгуки одного користувача на той самий заклад, кілька годин одного дня або кілька статистик за день. |

## Перевірка нормальних форм і кроки декомпозиції

### Початкова схема

Усі початкові відношення та їхні ключі наведені в таблиці функціональних залежностей вище; функціональні залежності PK від визначають усі неключові атрибути. Поля в DDL атомарні, тому схему можна вважати такою, що проходить 1NF. Таблиці з композитними ключами мають такі структури:

```text
VENUE_VENUE_TYPE(venue_id PK/FK, venue_type_id PK/FK)
VENUE_FEATURE(venue_id PK/FK, feature_id PK/FK)
FAVORITE(user_id PK/FK, venue_id PK/FK, created_at)
VENUE_STAFF(venue_id PK/FK, user_id PK/FK, role, added_by FK, added_at)
```

У `FAVORITE` `created_at`, а у `VENUE_STAFF` `role`, `added_by`, `added_at` залежать від повної пари ключа. Часткових залежностей немає, тож таблиці проходять 2NF. Транзитивної залежності в суворому наборі оголошених ключових ФЗ не встановлено; за бізнес-семантикою `USERS.status` дублює стан, заданий наявністю `deleted_at`, що є проблемою моделювання та цілісності, яку усуває наступний крок.

| Нормальна форма | Результат | Пояснення |
|---|---|---|
| 1NF | Так | Усі стовпці скалярні; nullable FK у `PHOTO` і `REPORT` не є списками чи повторюваними групами. |
| 2NF | Так | Неключові атрибути кожного складеного ключа залежать від повного ключа. |
| 3NF | Ні, за бізнес-семантикою стану акаунта | `status` дублює факт, закодований тим, чи є `deleted_at` NULL. Інші явні PK/UNIQUE-залежності не виявляють транзитивних залежностей. |

Тому найвища форма, яку цей аналіз приписує початковій схемі, — **2NF**. Це твердження стосується надлишкового представлення стану акаунта: CHECK-обмеження безпосередньо задає залежність від NULL-стану, а не відображає конкретну позначку часу як функцію `status`.

### Перехід до 1NF

Нова декомпозиція для 1NF не потрібна: початкові атрибути — одиничні значення. У тому числі обидва альтернативні FK у `PHOTO` і три у `REPORT` є скалярними полями, а не списками чи повторюваними групами. У початковому вигляді їхні ключі й атрибути:

```text
PHOTO(photo_id PK, venue_id FK NULL, review_id FK NULL, uploaded_by FK NULL, url, created_at)
REPORT(report_id PK, reporter_id FK NULL, review_id FK NULL, comment_id FK NULL,
       venue_id FK NULL, reason, status, handled_by FK NULL, created_at)
```

Значення з таблиці залежностей описують решту відношень; на цьому етапі всі вони та їхні ключі залишаються незмінними. Перенесення цілей у таблиці зв'язку нижче — окреме вдосконалення реляційної моделі, а не вимога для досягнення 1NF.

### Перехід до 2NF

Декомпозиція не потрібна: всі таблиці вже в 1NF, а в кожній таблиці з композитним ключем неключові атрибути залежать від повного ключа. Їхні структури та залежності наведені вище; інші таблиці мають одноколонкові PK. Отже, на кроці 2NF всі вихідні таблиці зберігають початкові атрибути й ключі. Додаткові `UNIQUE`-обмеження для відгуків, годин роботи та статистики виправляють пропущені бізнес-правила, а не часткові залежності.

### Перехід до 3NF

Для усунення дублювання статусу акаунта `USERS` декомпонується так:

```text
USERS(user_id PK, email UNIQUE, pass_hash, display_name, avatar_url, role, created_at)
USER_DELETION(user_id PK/FK -> USERS.user_id, deleted_at)
```

Відсутність рядка `USER_DELETION` означає активний акаунт; один рядок із `deleted_at` позначає видалений. Атрибути `status` і `deleted_at` видаляються з `USERS`.

Для явних зовнішніх ключів і обмеження однієї цілі поліморфні посилання переводяться в таблиці зв'язку:

```text
PHOTO(photo_id PK, uploaded_by FK, url, created_at)
PHOTO_VENUE(photo_id PK/FK -> PHOTO.photo_id, venue_id FK -> VENUE.venue_id)
PHOTO_REVIEW(photo_id PK/FK -> PHOTO.photo_id, review_id FK -> REVIEW.review_id)

REPORT(report_id PK, reporter_id FK, reason, status, handled_by FK, created_at)
REPORT_REVIEW(report_id PK/FK -> REPORT.report_id, review_id FK -> REVIEW.review_id)
REPORT_COMMENT(report_id PK/FK -> REPORT.report_id,
               comment_id FK -> REVIEW_COMMENT.review_comment_id)
REPORT_VENUE(report_id PK/FK -> REPORT.report_id, venue_id FK -> VENUE.venue_id)
```

Відкладені constraint-тригери у фінальному DDL гарантують рівно одну ціль для кожного `PHOTO` і `REPORT`. Це усуває неоднозначність поліморфних FK; сама початкова схема вже була атомарною.

Таблиці зв'язків перейменовано для узгодження з фінальною моделлю:

```text
VENUE_VENUE_TYPE(venue_id PK/FK, venue_type_id PK/FK) -> VENUE_TYPE_ASSIGNMENT
FAVORITE(user_id PK/FK, venue_id PK/FK, created_at) -> USER_FAVORITE
```

У фінальній схемі також зафіксовано відсутні раніше ключі:

```text
REVIEW: UNIQUE (venue_id, user_id)
WORKING_HOURS: UNIQUE (venue_id, weekday)
PROMOTION_STAT: UNIQUE (promotion_id, stat_date)
PROMOTION_STAT: CHECK (clicks <= impressions)
```

Ці обмеження відповідають бізнес-правилам і прибирають можливість дублювати той самий факт; вони не є декомпозиціями нормальних форм.

Повний перелік відношень фінальної схеми з атрибутами та ключами:

```text
USERS(user_id PK, email UNIQUE, pass_hash, display_name, avatar_url, role, created_at)
USER_DELETION(user_id PK/FK, deleted_at)
CITY(city_id PK, name, region)
VENUE_TYPE(venue_type_id PK, name UNIQUE)
FEATURE(feature_id PK, name UNIQUE)
VENUE(venue_id PK, city_id FK, created_by FK, status, name, description, address,
      latitude, longitude, phone_number, website, created_at)
VENUE_TYPE_ASSIGNMENT(venue_id PK/FK, venue_type_id PK/FK)
VENUE_FEATURE(venue_id PK/FK, feature_id PK/FK)
USER_FAVORITE(user_id PK/FK, venue_id PK/FK, created_at)
WORKING_HOURS(working_hours_id PK, venue_id FK, weekday, opens_at, closes_at,
              UNIQUE(venue_id, weekday))
MENU_ITEM(menu_item_id PK, venue_id FK, name, description, price, is_available)
MODERATION_ACTION(moderation_action_id PK, venue_id FK, moderator_id FK, action, note, created_at)
REVIEW(review_id PK, venue_id FK, user_id FK, rating, text, visited_on, status,
       created_at, updated_at, UNIQUE(venue_id, user_id))
VENUE_CLAIM(venue_claim_id PK, venue_id FK, claimant_id FK, contact_info, evidence,
            status, reviewed_by FK, reviewed_at, review_note, created_at)
VENUE_STAFF(venue_id PK/FK, user_id PK/FK, role, added_by FK, added_at)
PROMOTION(promotion_id PK, venue_id FK, created_by FK, type, title, description,
          image_url, starts_at, ends_at, status, reviewed_by FK, reviewed_at, review_note)
REVIEW_COMMENT(review_comment_id PK, review_id FK, user_id FK, parent_comment_id FK,
               text, is_official, created_at)
PHOTO(photo_id PK, uploaded_by FK, url, created_at)
PHOTO_VENUE(photo_id PK/FK, venue_id FK)
PHOTO_REVIEW(photo_id PK/FK, review_id FK)
REPORT(report_id PK, reporter_id FK, reason, status, handled_by FK, created_at)
REPORT_REVIEW(report_id PK/FK, review_id FK)
REPORT_COMMENT(report_id PK/FK, comment_id FK)
REPORT_VENUE(report_id PK/FK, venue_id FK)
PROMOTION_STAT(promotion_stat_id PK, promotion_id FK, stat_date, impressions, clicks,
               UNIQUE(promotion_id, stat_date))
```

Для `PHOTO` і `REPORT` кожен PK може з'явитися лише в одній із відповідних таблиць цілі; фінальні відкладені тригери додатково гарантують, що для батьківського запису існує рівно одна така ціль.

### Команди міграції наявних таблиць

Нижче — основні команди міграції даних із DDL лабораторної 2. Спочатку копіюються цілі у нові відношення, потім видаляються старі стовпці й обмеження. Для нових таблиць потрібні `CREATE TABLE`; остаточні типи, FK, дії каскаду та відкладені тригери наведено у [фінальному DDL](create_3nf.sql).

```sql
BEGIN;

CREATE TABLE USER_DELETION (
    user_id INT PRIMARY KEY REFERENCES USERS(user_id) ON DELETE CASCADE,
    deleted_at TIMESTAMPTZ NOT NULL
);
INSERT INTO USER_DELETION (user_id, deleted_at)
SELECT user_id, deleted_at FROM USERS WHERE status = 'deleted';
ALTER TABLE USERS
    DROP CONSTRAINT chk_users_deleted_consistency,
    DROP COLUMN status,
    DROP COLUMN deleted_at;
DROP TYPE user_status;

ALTER TABLE VENUE_VENUE_TYPE RENAME TO VENUE_TYPE_ASSIGNMENT;
ALTER TABLE FAVORITE RENAME TO USER_FAVORITE;

CREATE TABLE PHOTO_VENUE (
    photo_id INT PRIMARY KEY REFERENCES PHOTO(photo_id) ON DELETE CASCADE,
    venue_id INT NOT NULL REFERENCES VENUE(venue_id) ON DELETE CASCADE
);
CREATE TABLE PHOTO_REVIEW (
    photo_id INT PRIMARY KEY REFERENCES PHOTO(photo_id) ON DELETE CASCADE,
    review_id INT NOT NULL REFERENCES REVIEW(review_id) ON DELETE CASCADE
);
INSERT INTO PHOTO_VENUE (photo_id, venue_id)
SELECT photo_id, venue_id FROM PHOTO WHERE venue_id IS NOT NULL;
INSERT INTO PHOTO_REVIEW (photo_id, review_id)
SELECT photo_id, review_id FROM PHOTO WHERE review_id IS NOT NULL;
ALTER TABLE PHOTO
    DROP CONSTRAINT chk_photo_target_xor,
    DROP CONSTRAINT fk_photo_venue,
    DROP CONSTRAINT fk_photo_review,
    DROP COLUMN venue_id,
    DROP COLUMN review_id;

CREATE TABLE REPORT_REVIEW (
    report_id INT PRIMARY KEY REFERENCES REPORT(report_id) ON DELETE CASCADE,
    review_id INT NOT NULL REFERENCES REVIEW(review_id) ON DELETE CASCADE
);
CREATE TABLE REPORT_COMMENT (
    report_id INT PRIMARY KEY REFERENCES REPORT(report_id) ON DELETE CASCADE,
    comment_id INT NOT NULL REFERENCES REVIEW_COMMENT(review_comment_id) ON DELETE CASCADE
);
CREATE TABLE REPORT_VENUE (
    report_id INT PRIMARY KEY REFERENCES REPORT(report_id) ON DELETE CASCADE,
    venue_id INT NOT NULL REFERENCES VENUE(venue_id) ON DELETE CASCADE
);
INSERT INTO REPORT_REVIEW (report_id, review_id)
SELECT report_id, review_id FROM REPORT WHERE review_id IS NOT NULL;
INSERT INTO REPORT_COMMENT (report_id, comment_id)
SELECT report_id, comment_id FROM REPORT WHERE comment_id IS NOT NULL;
INSERT INTO REPORT_VENUE (report_id, venue_id)
SELECT report_id, venue_id FROM REPORT WHERE venue_id IS NOT NULL;
ALTER TABLE REPORT
    DROP CONSTRAINT chk_report_target_exactly_one_of_three,
    DROP CONSTRAINT fk_report_review,
    DROP CONSTRAINT fk_report_comment,
    DROP CONSTRAINT fk_report_venue,
    DROP COLUMN review_id,
    DROP COLUMN comment_id,
    DROP COLUMN venue_id;

ALTER TABLE REVIEW
    ADD CONSTRAINT uq_review_venue_user UNIQUE (venue_id, user_id);
ALTER TABLE WORKING_HOURS
    ADD CONSTRAINT uq_working_hours_venue_weekday UNIQUE (venue_id, weekday);
ALTER TABLE PROMOTION_STAT
    ADD CONSTRAINT uq_promotion_stat_promotion_date UNIQUE (promotion_id, stat_date),
    ADD CONSTRAINT chk_promotion_stat_clicks CHECK (clicks <= impressions);

COMMIT;
```

Перед запуском міграції слід усунути дублікати пар у трьох нових `UNIQUE`-обмеженнях; для `REVIEW` також потрібно врахувати nullable `user_id`. У production-середовищі слід спершу зробити резервну копію. Скрипт [create_3nf.sql](create_3nf.sql) є повним відтворюваним DDL для чистого створення схеми, тоді як наведені команди показують зміни для вже наявної бази.

## Фінальна схема у 3NF

Фінальний DDL знаходиться у файлі [create_3nf.sql](create_3nf.sql).
Нормалізована ER-діаграма з усіма новими таблицями знаходиться у файлі [erDiagram_3nf.png](erDiagram_3nf.png); її вихідний опис — [erDiagram_3nf.mmd](erDiagram_3nf.mmd).
Вимоги й опис сутностей фінальної схеми наведені в [spec.md](spec.md).

Він включає:

- окрему сутність `USER_DELETION`;
- окремі таблиці цілей для фото і скарг;
- відкладені тригерні перевірки рівно однієї цілі для кожного фото та звіту;
- унікальні обмеження для відгуків, годин роботи та денної статистики;
- перевірку `clicks <= impressions`;
- складені первинні ключі для асоціативних сутностей.

Видалення користувача моделюється так:

```text
active user  = відсутній USER_DELETION.user_id
deleted user = рівно один USER_DELETION.user_id
```

Фізичне видалення рядка `USERS` каскадно видаляє запис видалення та публікації з тих таблиць, які не налаштовані на анонімізацію. Для авторства зовнішні ключі залишаються `NULL`.

## Відомі проблеми у поточних артефактах

1. Початкові [ER-діаграма](../../1%20-%20ER%20Diagram/erDiagram.mmd) та [spec](../../1%20-%20ER%20Diagram/spec.md) залишаються артефактами лабораторії 1; їхні назви зв’язків можуть відрізнятися від таблиць фінального DDL. Нормалізована специфікація цієї лабораторії — [spec.md](spec.md).
2. Початковий [create.sql](../../2%20-%20DDL/create.sql) містить надлишкове представлення стану облікового запису й не має всіх унікальних обмежень бізнес-правил.
3. Початковий [example_data.sql](../../2%20-%20DDL/example_data.sql) відповідає старому поліморфному DDL; для нормалізованої схеми створено [example_data_3nf.sql](example_data_3nf.sql).

## Висновок

Початкова схема проходить 1NF і 2NF, але в моделі акаунта має надлишкове представлення стану видалення, описане вище. Фінальна схема розносить цей стан у `USER_DELETION`, перетворює поліморфні цілі на окремі зв'язки та додає відсутні обмеження цілісності.

Усі відношення фінального DDL мають залежності неключових атрибутів від ключів, без часткових залежностей; фінальну схему визначено як **3NF**. Поліморфні посилання у старому DDL були проблемою цілісності, але не самостійним порушенням 1NF–3NF.
