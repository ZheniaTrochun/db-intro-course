# Схема бази даних

Джерело істини: `migrations/001_initial_schema.sql` і `migrations/002_add_indexes.sql`. Схема містить 25 предметних таблиць і перебуває у 3НФ. Позначка `?` після стовпця означає, що він допускає `NULL`, решта стовпців `NOT NULL`.

## Діаграма сутність-зв'язок (ERD)

```mermaid
erDiagram
  USERS ||--o| USER_DELETION : has
  USERS ||--o{ USER_FAVORITE : saves
  CITY ||--o{ VENUE : contains
  USERS |o--o{ VENUE : creates
  VENUE ||--o{ VENUE_TYPE_ASSIGNMENT : has
  VENUE_TYPE ||--o{ VENUE_TYPE_ASSIGNMENT : assigned
  VENUE ||--o{ VENUE_FEATURE : has
  FEATURE ||--o{ VENUE_FEATURE : assigned
  VENUE ||--o{ WORKING_HOURS : opens
  VENUE ||--o{ MENU_ITEM : offers
  VENUE ||--o{ MODERATION_ACTION : moderated
  USERS ||--o{ MODERATION_ACTION : performs
  VENUE ||--o{ REVIEW : receives
  USERS |o--o{ REVIEW : writes
  REVIEW ||--o{ REVIEW_COMMENT : has
  REVIEW_COMMENT |o--o{ REVIEW_COMMENT : replies
  VENUE ||--o{ VENUE_CLAIM : claimed
  VENUE ||--o{ VENUE_STAFF : employs
  VENUE ||--o{ PROMOTION : promotes
  PROMOTION ||--o{ PROMOTION_STAT : measured
  USERS |o--o{ PHOTO : uploads
  PHOTO ||--o| PHOTO_VENUE : venue_target
  VENUE ||--o{ PHOTO_VENUE : pictured
  PHOTO ||--o| PHOTO_REVIEW : review_target
  REVIEW ||--o{ PHOTO_REVIEW : pictured
  USERS |o--o{ REPORT : submits
  REPORT ||--o| REPORT_REVIEW : review_target
  REVIEW ||--o{ REPORT_REVIEW : reported
  REPORT ||--o| REPORT_COMMENT : comment_target
  REVIEW_COMMENT ||--o{ REPORT_COMMENT : reported
  REPORT ||--o| REPORT_VENUE : venue_target
  VENUE ||--o{ REPORT_VENUE : reported
```

## Таблиці

### Користувачі та обране

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `users` | `user_id SERIAL`, `email VARCHAR(254)`, `pass_hash TEXT`, `display_name VARCHAR(50)`, `avatar_url TEXT?`, `role user_role`, `created_at TIMESTAMPTZ` | PK `user_id`; UNIQUE `email`; роль типово `user` |
| `user_deletion` | `user_id INT`, `deleted_at TIMESTAMPTZ` | PK і FK `user_id → users`; видалення користувача каскадне |
| `user_favorite` | `user_id INT`, `venue_id INT`, `created_at TIMESTAMPTZ` | Складений PK (`user_id`, `venue_id`); обидва FK каскадні |

`user_deletion` зберігає стан м'якого видалення окремо від профілю. `user_favorite` реалізує зв'язок M:N користувачів і закладів.

### Міста й заклади

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `city` | `city_id SERIAL`, `name VARCHAR(255)`, `region VARCHAR(255)` | PK `city_id` |
| `venue` | `venue_id SERIAL`, `city_id INT`, `created_by INT?`, `status venue_status`, `name VARCHAR(255)`, `description TEXT`, `address TEXT`, `latitude DOUBLE PRECISION`, `longitude DOUBLE PRECISION`, `phone_number VARCHAR(20)`, `website TEXT`, `created_at TIMESTAMPTZ` | PK `venue_id`; FK міста; автор SET NULL; CHECK широти −90…90 та довготи −180…180; статус типово `pending` |
| `venue_type` | `venue_type_id SERIAL`, `name VARCHAR(255)` | PK `venue_type_id`; UNIQUE `name` |
| `venue_type_assignment` | `venue_id INT`, `venue_type_id INT` | Складений PK; обидва FK каскадні |
| `feature` | `feature_id SERIAL`, `name VARCHAR(255)` | PK `feature_id`; UNIQUE `name` |
| `venue_feature` | `venue_id INT`, `feature_id INT` | Складений PK; обидва FK каскадні |
| `working_hours` | `working_hours_id SERIAL`, `venue_id INT`, `weekday SMALLINT`, `opens_at TIME`, `closes_at TIME` | PK `working_hours_id`; UNIQUE (`venue_id`, `weekday`); CHECK `weekday` 1–7; FK закладу каскадний |
| `menu_item` | `menu_item_id SERIAL`, `venue_id INT`, `name VARCHAR(255)`, `description TEXT`, `price DECIMAL(10,2)`, `is_available BOOLEAN` | PK `menu_item_id`; CHECK `price >= 0`; FK закладу каскадний; `is_available` типово `TRUE` |
| `moderation_action` | `moderation_action_id SERIAL`, `venue_id INT`, `moderator_id INT`, `action moderation_action_action`, `note TEXT`, `created_at TIMESTAMPTZ` | PK `moderation_action_id`; FK закладу каскадний; FK модератора RESTRICT |

`venue_type_assignment` та `venue_feature` реалізують M:N зв'язки закладів із типами й особливостями. `moderation_action` зберігає історію рішень щодо закладу.

### Відгуки, коментарі та фото

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `review` | `review_id SERIAL`, `venue_id INT`, `user_id INT?`, `rating SMALLINT`, `text TEXT`, `visited_on DATE`, `status review_status`, `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ` | PK `review_id`; UNIQUE (`venue_id`, `user_id`); CHECK рейтинг 1–10; FK закладу CASCADE; FK автора SET NULL |
| `review_comment` | `review_comment_id SERIAL`, `review_id INT`, `user_id INT?`, `parent_comment_id INT?`, `text TEXT`, `is_official BOOLEAN`, `created_at TIMESTAMPTZ` | PK `review_comment_id`; FK відгуку і батьківського коментаря CASCADE; FK автора SET NULL; `is_official` типово `FALSE` |
| `photo` | `photo_id SERIAL`, `uploaded_by INT?`, `url TEXT`, `created_at TIMESTAMPTZ` | PK `photo_id`; FK користувача SET NULL |
| `photo_venue` | `photo_id INT`, `venue_id INT` | PK `photo_id`; FK фото й закладу CASCADE |
| `photo_review` | `photo_id INT`, `review_id INT` | PK `photo_id`; FK фото й відгуку CASCADE |

### Власники та реклама

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `venue_claim` | `venue_claim_id SERIAL`, `venue_id INT`, `claimant_id INT`, `contact_info TEXT`, `evidence TEXT`, `status venue_claim_status`, `reviewed_by INT?`, `reviewed_at TIMESTAMPTZ?`, `review_note TEXT?`, `created_at TIMESTAMPTZ` | PK `venue_claim_id`; FK закладу CASCADE; заявник RESTRICT; рецензент SET NULL; статус типово `pending` |
| `venue_staff` | `venue_id INT`, `user_id INT`, `role venue_staff_role`, `added_by INT?`, `added_at TIMESTAMPTZ` | Складений PK (`venue_id`, `user_id`); FK закладу й працівника CASCADE; `added_by` SET NULL |
| `promotion` | `promotion_id SERIAL`, `venue_id INT`, `created_by INT?`, `type promotion_type`, `title TEXT`, `description TEXT`, `image_url TEXT`, `starts_at TIMESTAMPTZ`, `ends_at TIMESTAMPTZ`, `status promotion_status`, `reviewed_by INT?`, `reviewed_at TIMESTAMPTZ?`, `review_note TEXT?` | PK `promotion_id`; CHECK `ends_at >= starts_at`; FK закладу CASCADE; FK користувачів SET NULL; статус типово `draft`; тип типово `featured` |
| `promotion_stat` | `promotion_stat_id SERIAL`, `promotion_id INT`, `stat_date DATE`, `impressions INT`, `clicks INT` | PK `promotion_stat_id`; UNIQUE (`promotion_id`, `stat_date`); CHECK покази й кліки невід'ємні та `clicks <= impressions`; FK кампанії CASCADE |

### Скарги

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `report` | `report_id SERIAL`, `reporter_id INT?`, `reason TEXT`, `status report_status`, `handled_by INT?`, `created_at TIMESTAMPTZ` | PK `report_id`; обидва FK користувачів SET NULL; статус типово `open` |
| `report_review` | `report_id INT`, `review_id INT` | PK `report_id`; FK скарги й відгуку CASCADE |
| `report_comment` | `report_id INT`, `comment_id INT` | PK `report_id`; FK скарги й коментаря CASCADE |
| `report_venue` | `report_id INT`, `venue_id INT` | PK `report_id`; FK скарги й закладу CASCADE |

Для кожної скарги та кожного фото відкладені constraint-тригери вимагають рівно одну ціль. Через це перед видаленням закладу чи відгуку пов'язані записи фото та скарг треба видалити в тій самій транзакції.

## ENUM

| Тип | Значення | Типове |
|---|---|---|
| `user_role` | `user`, `moderator`, `admin` | `user` |
| `venue_status` | `pending`, `approved`, `rejected` | `pending` |
| `moderation_action_action` | `approve`, `reject`, `request_changes` | — |
| `review_status` | `visible`, `hidden` | `visible` |
| `venue_claim_status` | `pending`, `approved`, `rejected` | `pending` |
| `venue_staff_role` | `owner`, `manager` | — |
| `promotion_type` | `featured`, `offer` | `featured` |
| `promotion_status` | `draft`, `pending`, `active`, `ended`, `rejected` | `draft` |
| `report_status` | `open`, `resolved`, `dismissed` | `open` |

## Обмеження та нормалізація

- Первинні та зовнішні ключі забезпечують ідентичність і посилальну цілісність; каскадні правила вказані в таблицях вище.
- CHECK-обмеження перевіряють координати, дні роботи, ціни, рейтинг, інтервали кампаній і статистику показів.
- Схема розділяє м'яке видалення (`user_deletion`), M:N обране, типи та особливості, цілі фото й скарг на окремі таблиці.
- Службова `schema_migrations(filename, applied_at)` веде облік міграцій і не входить до 25 предметних таблиць.

## Стратегія індексування

Усього 36 індексів. 31 PostgreSQL створює сам під 25 PK і 6 UNIQUE. Частину запитів вони вже покривають, бо працює лівий префікс складеного ключа:
- UNIQUE (`venue_id`, `user_id`) у `review` знаходить відгуки закладу;
- PK (`user_id`, `venue_id`) в `user_favorite` знаходить обрані заклади користувача;
- UNIQUE (`promotion_id`, `stat_date`) знаходить статистику акції.

Ще 5 індексів додає міграція `002_add_indexes.sql` під конкретні запити й зовнішні ключі без індексу:

| Індекс | Стовпці | Для чого |
|---|---|---|
| `idx_venue_city_status` | `venue (city_id, status)` | заклади міста з фільтром статусу (`venuesByCity`), активні акції міста (`activePromotionsByCity`) |
| `idx_review_venue_visible_recent` | `review (venue_id, created_at DESC, review_id DESC) WHERE status = 'visible'` | останні відгуки закладу (`latestVenueReviews`). Частковий індекс: приховані відгуки в нього не потрапляють, а порядок рядків уже збігається з `ORDER BY`, тому окреме сортування не потрібне |
| `idx_review_comment_review` | `review_comment (review_id)` | коментарі відгуку, видалення відгуку й закладу, каскад `ON DELETE` |
| `idx_photo_review_review` | `photo_review (review_id)` | фото відгуку при видаленні |
| `idx_promotion_venue` | `promotion (venue_id)` | JOIN акцій із закладами в CTR і активних акціях |

На демо-даних (десятки рядків) планувальник обирає повне сканування, бо воно дешевше. Перевірити, що індекс підходить до запиту, можна так: `SET enable_seqscan = off;` і `EXPLAIN` запиту, у плані буде `Index Scan using ...`.

Індекси на інші зовнішні ключі не додавали: кожен індекс сповільнює `INSERT` і `UPDATE`, тому індексуємо лише те, що реально читають запити.
