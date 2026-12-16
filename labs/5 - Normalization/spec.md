# Shawarmap — специфікація нормалізованої схеми (3НФ)

Цей документ описує схему після нормалізації для лабораторної роботи 5. Специфікація лабораторної 1 залишається окремо й не змінюється цим документом. Канонічні SQL-визначення та ER-діаграма: [create_3nf.sql](create_3nf.sql), [erDiagram_3nf.png](erDiagram_3nf.png); тестові дані: [example_data_3nf.sql](example_data_3nf.sql).

## Призначення та користувачі

Shawarmap — платформа для пошуку, огляду й оцінки закладів, що продають шаурму, буріто, донер-кебаб та подібні страви.

- **Гість** переглядає заклади й відгуки без облікового запису.
- **Користувач** пропонує заклади, пише відгуки й коментарі, додає заклади в обране та подає скарги.
- **Власник або менеджер закладу** веде сторінку закладу, меню, години роботи, фотографії та рекламні кампанії.
- **Модератор** розглядає заклади, рекламу та скарги, а також приховує порушні відгуки.
- **Адміністратор** перевіряє заявки на володіння та керує ролями доступу.

## Бізнес-правила

- Новий заклад має статус `pending`; лише заклад зі статусом `approved` показується як підтверджений. Кожне рішення модератора зберігається в `MODERATION_ACTION`.
- Оцінка відгуку — ціле число від 1 до 10. Середня оцінка не зберігається, а обчислюється з відгуків.
- Для пари «заклад — авторизований користувач» допускається не більше одного відгуку. Автор може бути `NULL`, наприклад після видалення користувача.
- Запис у `USER_DELETION` фіксує час видалення облікового запису; його відсутність означає активний обліковий запис. Таблиця не зберігає статус у `USERS` і не очищає персональні поля. Фізичне видалення рядка `USERS` запускає дії FK, визначені в DDL.
- Заклад може мати кількох співробітників із роллю `owner` або `manager`. Заявка на володіння зберігається в `VENUE_CLAIM`.
- Персонал може відповідати на відгуки від імені закладу. Для `is_official = TRUE` автор коментаря має бути співробітником закладу, якого стосується відгук.
- Рекламну кампанію створює персонал закладу; кампанія має тип, період дії та статус модерації. Реклама не змінює рейтинг закладу.
- `PROMOTION_STAT` зберігає денні покази та кліки. Кліки невід’ємні та не перевищують показів; CTR обчислюється з цих значень.
- Скарга стосується рівно одного відгуку, коментаря або закладу. Фотографія стосується рівно одного закладу або відгуку.
- Середовище зберігає URL фотографій, а не самі файли.

## Відношення, атрибути та ключі

Позначення `PK` — первинний ключ, `FK` — зовнішній ключ, `UNIQUE` — унікальне обмеження. Типи, значення enum, значення за замовчуванням і повні FK-дії визначені в [DDL](create_3nf.sql).

```text
USERS(
  user_id SERIAL PK, email VARCHAR(254) UNIQUE, pass_hash TEXT,
  display_name VARCHAR(50), avatar_url TEXT NULL, role user_role, created_at TIMESTAMPTZ
)

USER_DELETION(
  user_id INT PK/FK -> USERS.user_id, deleted_at TIMESTAMPTZ
)

CITY(city_id SERIAL PK, name VARCHAR(255), region VARCHAR(255))
VENUE_TYPE(venue_type_id SERIAL PK, name VARCHAR(255) UNIQUE)
FEATURE(feature_id SERIAL PK, name VARCHAR(255) UNIQUE)

VENUE(
  venue_id SERIAL PK, city_id INT FK -> CITY.city_id,
  created_by INT NULL FK -> USERS.user_id, status venue_status,
  name VARCHAR(255), description TEXT, address TEXT,
  latitude DOUBLE PRECISION, longitude DOUBLE PRECISION,
  phone_number VARCHAR(20), website TEXT, created_at TIMESTAMPTZ
)

VENUE_TYPE_ASSIGNMENT(
  venue_id INT PK/FK -> VENUE.venue_id,
  venue_type_id INT PK/FK -> VENUE_TYPE.venue_type_id
)
VENUE_FEATURE(
  venue_id INT PK/FK -> VENUE.venue_id,
  feature_id INT PK/FK -> FEATURE.feature_id
)
USER_FAVORITE(
  user_id INT PK/FK -> USERS.user_id,
  venue_id INT PK/FK -> VENUE.venue_id, created_at TIMESTAMPTZ
)

WORKING_HOURS(
  working_hours_id SERIAL PK, venue_id INT FK -> VENUE.venue_id,
  weekday SMALLINT, opens_at TIME, closes_at TIME, UNIQUE(venue_id, weekday)
)
MENU_ITEM(
  menu_item_id SERIAL PK, venue_id INT FK -> VENUE.venue_id,
  name VARCHAR(255), description TEXT, price DECIMAL(10,2), is_available BOOLEAN
)
MODERATION_ACTION(
  moderation_action_id SERIAL PK, venue_id INT FK -> VENUE.venue_id,
  moderator_id INT FK -> USERS.user_id, action moderation_action_action,
  note TEXT, created_at TIMESTAMPTZ
)

REVIEW(
  review_id SERIAL PK, venue_id INT FK -> VENUE.venue_id,
  user_id INT NULL FK -> USERS.user_id, rating SMALLINT, text TEXT,
  visited_on DATE, status review_status, created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ, UNIQUE(venue_id, user_id)
)
VENUE_CLAIM(
  venue_claim_id SERIAL PK, venue_id INT FK -> VENUE.venue_id,
  claimant_id INT FK -> USERS.user_id, contact_info TEXT, evidence TEXT,
  status venue_claim_status, reviewed_by INT NULL FK -> USERS.user_id,
  reviewed_at TIMESTAMPTZ NULL, review_note TEXT NULL, created_at TIMESTAMPTZ
)
VENUE_STAFF(
  venue_id INT PK/FK -> VENUE.venue_id, user_id INT PK/FK -> USERS.user_id,
  role venue_staff_role, added_by INT NULL FK -> USERS.user_id, added_at TIMESTAMPTZ
)
PROMOTION(
  promotion_id SERIAL PK, venue_id INT FK -> VENUE.venue_id,
  created_by INT NULL FK -> USERS.user_id, type promotion_type,
  title TEXT, description TEXT, image_url TEXT, starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ, status promotion_status,
  reviewed_by INT NULL FK -> USERS.user_id, reviewed_at TIMESTAMPTZ NULL,
  review_note TEXT NULL
)
REVIEW_COMMENT(
  review_comment_id SERIAL PK, review_id INT FK -> REVIEW.review_id,
  user_id INT NULL FK -> USERS.user_id,
  parent_comment_id INT NULL FK -> REVIEW_COMMENT.review_comment_id,
  text TEXT, is_official BOOLEAN, created_at TIMESTAMPTZ
)

PHOTO(
  photo_id SERIAL PK, uploaded_by INT NULL FK -> USERS.user_id,
  url TEXT, created_at TIMESTAMPTZ
)
PHOTO_VENUE(
  photo_id INT PK/FK -> PHOTO.photo_id, venue_id INT FK -> VENUE.venue_id
)
PHOTO_REVIEW(
  photo_id INT PK/FK -> PHOTO.photo_id, review_id INT FK -> REVIEW.review_id
)

REPORT(
  report_id SERIAL PK, reporter_id INT NULL FK -> USERS.user_id,
  reason TEXT, status report_status, handled_by INT NULL FK -> USERS.user_id,
  created_at TIMESTAMPTZ
)
REPORT_REVIEW(
  report_id INT PK/FK -> REPORT.report_id, review_id INT FK -> REVIEW.review_id
)
REPORT_COMMENT(
  report_id INT PK/FK -> REPORT.report_id,
  comment_id INT FK -> REVIEW_COMMENT.review_comment_id
)
REPORT_VENUE(
  report_id INT PK/FK -> REPORT.report_id, venue_id INT FK -> VENUE.venue_id
)

PROMOTION_STAT(
  promotion_stat_id SERIAL PK, promotion_id INT FK -> PROMOTION.promotion_id,
  stat_date DATE, impressions INT, clicks INT, UNIQUE(promotion_id, stat_date)
)
```

## Зв’язки та кратність

- Один `CITY` може містити багато `VENUE`; кожен заклад належить рівно одному місту.
- Один `USER` може створити багато `VENUE`; у закладу може не бути автора (`created_by IS NULL`).
- `VENUE` та `VENUE_TYPE`, а також `VENUE` та `FEATURE` мають зв’язки M:N через `VENUE_TYPE_ASSIGNMENT` і `VENUE_FEATURE`.
- `USERS` та `VENUE` мають зв’язок M:N через `USER_FAVORITE` для обраного та через `VENUE_STAFF` для персоналу.
- `VENUE` має багато `WORKING_HOURS`, `MENU_ITEM`, `MODERATION_ACTION`, `REVIEW`, `VENUE_CLAIM` і `PROMOTION`.
- Один `USER` може виконати багато `MODERATION_ACTION`; кожна дія має одного модератора.
- Кожен `REVIEW` стосується одного `VENUE` і може мати одного автора або `NULL`; один користувач може написати відгуки для різних закладів.
- `REVIEW` має багато `REVIEW_COMMENT` і може мати багато `PHOTO_REVIEW`; кожен коментар належить одному відгуку, має не більше одного автора, а коментарі можуть вкладатися через `parent_comment_id`.
- Один `USER` може завантажити багато `PHOTO`; після фізичного видалення користувача `uploaded_by` стає `NULL`.
- Один `PHOTO` має рівно один цільовий рядок — у `PHOTO_VENUE` або `PHOTO_REVIEW`. `photo_id` є PK в обох таблицях зв’язку, тож один вид цілі не може бути повторений; відкладені тригери забороняють відсутню або подвійну ціль.
- Один `USER` може подати багато `REPORT` та `VENUE_CLAIM`; кожна скарга має не більше одного автора, а кожна заявка має одного заявника.
- `REPORT` має не більше одного користувача-обробника та рівно один цільовий рядок — у `REPORT_REVIEW`, `REPORT_COMMENT` або `REPORT_VENUE`. `report_id` є PK у кожній таблиці цілі; відкладені тригери перевіряють, що для скарги встановлено рівно одну ціль.
- `VENUE_CLAIM` має не більше одного користувача-рецензента.
- `PROMOTION` має не більше одного автора та не більше одного модератора-рецензента; обидва можуть бути `NULL`.
- Один `USER` може мати нуль або один `USER_DELETION`; кожен запис видалення стосується рівно одного користувача.
- Один `PROMOTION` має багато денних рядків `PROMOTION_STAT`, але не більше одного рядка за дату.

## Обмеження цілісності

- `VENUE.latitude` у діапазоні −90…90, `longitude` у діапазоні −180…180.
- `WORKING_HOURS.weekday` у діапазоні 1…7; для пари заклад/день допускається один запис.
- Ціна `MENU_ITEM` невід’ємна.
- `REVIEW.rating` у діапазоні 1…10; пара `(venue_id, user_id)` унікальна. У PostgreSQL nullable `user_id` допускає кілька анонімних відгуків для одного закладу.
- `PROMOTION.ends_at` не раніше `starts_at`.
- Для `PROMOTION_STAT` значення `impressions` та `clicks` невід’ємні, `clicks <= impressions`, пара `(promotion_id, stat_date)` унікальна.
- Рівно одна ціль для `PHOTO` та `REPORT` перевіряється відкладеними constraint-тригерами під час завершення транзакції.
- Зовнішні ключі в [DDL](create_3nf.sql) визначають правила каскадного видалення, встановлення `NULL` або заборони видалення.

## Enum-типи

- `user_role`: `user`, `moderator`, `admin`
- `venue_status`: `pending`, `approved`, `rejected`
- `moderation_action_action`: `approve`, `reject`, `request_changes`
- `review_status`: `visible`, `hidden`
- `venue_claim_status`: `pending`, `approved`, `rejected`
- `venue_staff_role`: `owner`, `manager`
- `promotion_type`: `featured`, `offer`
- `promotion_status`: `draft`, `pending`, `active`, `ended`, `rejected`
- `report_status`: `open`, `resolved`, `dismissed`

## Примітки щодо меж моделі

- Перевірка, що автор офіційного коментаря є співробітником відповідного закладу, а творець реклами є персоналом цього закладу, є бізнес-правилами; DDL задає потрібні FK, але не реалізує їх окремими тригерами.
- Права доступу, автентифікація, обробка платежів за рекламу та самі файли фотографій перебувають поза межами цієї схеми.
