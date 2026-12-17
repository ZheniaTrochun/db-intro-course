# Shawarmap: специфікація проєкту

Курсова робота з дисципліни «Бази даних».

**Позначення:** ✅ реалізовано · 🟡 реалізовано частково · ⬜ заплановано

## 1. Загальні відомості

### 1.1. Призначення
Shawarmap — backend платформи для пошуку, огляду та оцінки закладів, що продають шаурму, буріто, донер-кебаб та подібні страви.

### 1.2. Мета
Спроєктувати реляційну базу даних у 3НФ і реалізувати над нею транзакційні сценарії, вибірки та аналітичні запити з тестами, контейнеризацією й документацією.

### 1.3. Команда

| Учасник | Зріз | Папка | Додатково |
|---|---|---|---|
| Олег | Заклади й модерація | `src/venues` | `docs/schema.md` |
| Андрій | Відгуки й коментарі | `src/reviews` | Демо-дані |
| Роман | Власники, реклама, акаунти | `src/business` | Каркас проєкту, `README.md` |

## 2. Межі проєкту

**Входить:** схема PostgreSQL, міграції, демо-дані, сценарії CRUD та аналітики, тести, Docker Compose, документація.

**Не входить:**
- фронтенд;
- HTTP API (узгоджено з викладачем);
- автентифікація та сесії: ідентифікатор користувача передається у функцію параметром.

Кожен сценарій — це TypeScript-функція в `src/<зріз>/`, яку викликають тести та `src/demo.ts`.

## 3. Ролі користувачів

| Роль | Де зберігається | Можливості |
|---|---|---|
| Користувач | `users.role = 'user'` | Пропонує заклади, пише, редагує й видаляє власні відгуки, має список обраних |
| Модератор | `users.role = 'moderator'` | Схвалює або відхиляє заклади, видаляє чужі відгуки, обробляє заявки на володіння |
| Адміністратор | `users.role = 'admin'` | Має ті самі права, що й модератор (видалення чужих відгуків, обробка заявок на володіння) |
| Власник | `venue_staff.role = 'owner'` | Керує рекламними кампаніями свого закладу |
| Менеджер | `venue_staff.role = 'manager'` | Керує рекламними кампаніями закладу |

Власник і менеджер — це ролі щодо конкретного закладу, а не глобальні ролі.

## 4. Технологічний стек

| Компонент | Технологія |
|---|---|
| Мова | TypeScript 7 |
| Середовище | Node.js 24 (`node:24-slim`) |
| СУБД | PostgreSQL 17 (`postgres:17.5-alpine`) |
| ORM | Prisma ORM 8 (rc), `@prisma/orm-postgres` |
| Прямий SQL | `pg` |
| Конфігурація | `dotenv` |
| Дати й час | `temporal-polyfill` |
| Запуск TypeScript | `tsx` |
| Тестування | Vitest, `@vitest/coverage-v8` |
| Контейнеризація | Docker, Docker Compose |

## 5. Архітектура

Проєкт поділений на вертикальні зрізи за предметними областями.

```mermaid
flowchart TD
    A[src/demo.ts та тести] --> S[Функції зрізів]
    S --> V[Валідатори]
    S --> T[withTransaction]
    S --> R[Репозиторії]
    S --> AN[Аналітика]
    T --> O[Prisma ORM]
    R --> O
    AN --> Q[sql: параметризований SQL]
    O --> DB[(PostgreSQL 17)]
    Q --> DB
```

| Файл у зрізі | Відповідальність |
|---|---|
| `validators.ts` | Перевірка вхідних даних без звернення до БД |
| `service.ts` | Бізнес-логіка та транзакції |
| `repository.ts` | Прості вибірки |
| `analytics.ts` | Аналітичні запити |
| `index.ts` | Публічний інтерфейс зрізу |
| `demo.ts` | Демонстрація сценаріїв |

У зрізі `src/business` вибірки `activePromotionsByCity` і `venueStaff` реалізовані через `sql()`, а не через ORM.

Роль `models/` виконує `src/prisma/contract.prisma`.

## 6. Модель даних

Джерело істини — `migrations/001_initial_schema.sql` і `migrations/002_add_indexes.sql`: 25 таблиць, 9 типів ENUM, 9 CHECK-обмежень, 7 тригерів, 36 індексів.

### 6.1. ER-діаграма

```mermaid
erDiagram
    USERS ||--o| USER_DELETION : has
    USERS ||--o{ USER_FAVORITE : saves
    VENUE ||--o{ USER_FAVORITE : saved_in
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
    USERS |o--o{ REVIEW_COMMENT : writes
    REVIEW_COMMENT |o--o{ REVIEW_COMMENT : replies
    VENUE ||--o{ VENUE_CLAIM : claimed
    USERS ||--o{ VENUE_CLAIM : submits
    VENUE ||--o{ VENUE_STAFF : employs
    USERS ||--o{ VENUE_STAFF : works
    VENUE ||--o{ PROMOTION : promotes
    PROMOTION ||--o{ PROMOTION_STAT : measured
    USERS |o--o{ PHOTO : uploads
    PHOTO ||--o| PHOTO_VENUE : targets
    VENUE ||--o{ PHOTO_VENUE : shown
    PHOTO ||--o| PHOTO_REVIEW : targets
    REVIEW ||--o{ PHOTO_REVIEW : shown
    USERS |o--o{ REPORT : submits
    REPORT ||--o| REPORT_REVIEW : targets
    REVIEW ||--o{ REPORT_REVIEW : reported
    REPORT ||--o| REPORT_COMMENT : targets
    REVIEW_COMMENT ||--o{ REPORT_COMMENT : reported
    REPORT ||--o| REPORT_VENUE : targets
    VENUE ||--o{ REPORT_VENUE : reported
```

Додаткові посилання на `USERS`, не показані на діаграмі: `venue_claim.reviewed_by`, `venue_staff.added_by`, `promotion.created_by`, `promotion.reviewed_by`, `report.handled_by`.

### 6.2. Таблиці

Стовпці зі знаком `?` допускають NULL, решта — NOT NULL.

**Користувачі**

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `users` | `user_id`, `email`, `pass_hash`, `display_name`, `avatar_url?`, `role`, `created_at` | PK `user_id`; UNIQUE `email` |
| `user_deletion` | `user_id`, `deleted_at` | PK = FK `users`, CASCADE |
| `user_favorite` | `user_id`, `venue_id`, `created_at` | PK (`user_id`, `venue_id`); CASCADE |

**Заклади**

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `city` | `city_id`, `name`, `region` | PK |
| `venue` | `venue_id`, `city_id`, `created_by?`, `status`, `name`, `description`, `address`, `latitude`, `longitude`, `phone_number`, `website`, `created_at` | FK `city`; FK `users` SET NULL; CHECK координат |
| `venue_type` | `venue_type_id`, `name` | UNIQUE `name` |
| `venue_type_assignment` | `venue_id`, `venue_type_id` | Складений PK; CASCADE |
| `feature` | `feature_id`, `name` | UNIQUE `name` |
| `venue_feature` | `venue_id`, `feature_id` | Складений PK; CASCADE |
| `working_hours` | `working_hours_id`, `venue_id`, `weekday`, `opens_at`, `closes_at` | UNIQUE (`venue_id`, `weekday`); CHECK 1–7; CASCADE |
| `menu_item` | `menu_item_id`, `venue_id`, `name`, `description`, `price`, `is_available` | `price DECIMAL(10,2) >= 0`; CASCADE |
| `moderation_action` | `moderation_action_id`, `venue_id`, `moderator_id`, `action`, `note`, `created_at` | FK `venue` CASCADE; FK `users` RESTRICT |

**Відгуки й вміст**

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `review` | `review_id`, `venue_id`, `user_id?`, `rating`, `text`, `visited_on`, `status`, `created_at`, `updated_at` | UNIQUE (`venue_id`, `user_id`); CHECK `rating` 1–10; FK `venue` CASCADE; FK `users` SET NULL |
| `review_comment` | `review_comment_id`, `review_id`, `user_id?`, `parent_comment_id?`, `text`, `is_official`, `created_at` | FK `review` CASCADE; самопосилання CASCADE; FK `users` SET NULL |
| `photo` | `photo_id`, `uploaded_by?`, `url`, `created_at` | FK `users` SET NULL |
| `photo_venue` | `photo_id`, `venue_id` | PK `photo_id`; CASCADE |
| `photo_review` | `photo_id`, `review_id` | PK `photo_id`; CASCADE |

**Бізнес**

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `venue_claim` | `venue_claim_id`, `venue_id`, `claimant_id`, `contact_info`, `evidence`, `status`, `reviewed_by?`, `reviewed_at?`, `review_note?`, `created_at` | FK `venue` CASCADE; `claimant_id` RESTRICT; `reviewed_by` SET NULL |
| `venue_staff` | `venue_id`, `user_id`, `role`, `added_by?`, `added_at` | PK (`venue_id`, `user_id`); CASCADE; `added_by` SET NULL |
| `promotion` | `promotion_id`, `venue_id`, `created_by?`, `type`, `title`, `description`, `image_url`, `starts_at`, `ends_at`, `status`, `reviewed_by?`, `reviewed_at?`, `review_note?` | CHECK `ends_at >= starts_at`; FK `venue` CASCADE; користувачі SET NULL |
| `promotion_stat` | `promotion_stat_id`, `promotion_id`, `stat_date`, `impressions`, `clicks` | UNIQUE (`promotion_id`, `stat_date`); CHECK `0 <= clicks <= impressions`; CASCADE |

У ORM-контракті колонка `promotion.type` має ім'я поля `_type`.

**Скарги**

| Таблиця | Стовпці | Ключі та правила |
|---|---|---|
| `report` | `report_id`, `reporter_id?`, `reason`, `status`, `handled_by?`, `created_at` | Користувачі SET NULL |
| `report_review` | `report_id`, `review_id` | PK `report_id`; CASCADE |
| `report_comment` | `report_id`, `comment_id` | PK `report_id`; CASCADE |
| `report_venue` | `report_id`, `venue_id` | PK `report_id`; CASCADE |

Службова таблиця `schema_migrations` (`filename`, `applied_at`) не входить до 25 таблиць.

### 6.3. Типи ENUM

| Тип | Значення | Типове |
|---|---|---|
| `user_role` | user, moderator, admin | user |
| `venue_status` | pending, approved, rejected | pending |
| `moderation_action_action` | approve, reject, request_changes | — |
| `review_status` | visible, hidden | visible |
| `venue_claim_status` | pending, approved, rejected | pending |
| `venue_staff_role` | owner, manager | — |
| `promotion_type` | featured, offer | featured |
| `promotion_status` | draft, pending, active, ended, rejected | draft |
| `report_status` | open, resolved, dismissed | open |

### 6.4. Тригери

Усі 7 тригерів відкладені (`DEFERRABLE INITIALLY DEFERRED`), тобто перевіряються під час COMMIT.

| Функція | Таблиці | Правило |
|---|---|---|
| `check_photo_target` | `photo`, `photo_venue`, `photo_review` (3) | Фото має рівно одну ціль |
| `check_report_target` | `report`, `report_review`, `report_comment`, `report_venue` (4) | Скарга має рівно одну ціль |

Наслідок: перед видаленням відгуку, коментаря чи закладу треба явно видалити пов'язані фото й скарги, інакше транзакція відкотиться.

### 6.5. Індекси

36 індексів: 31 створюється автоматично (25 для первинних ключів і 6 для UNIQUE: `users.email`, `venue_type.name`, `feature.name`, `working_hours`, `review`, `promotion_stat`), ще 5 додає `migrations/002_add_indexes.sql` під запити зрізів. Докладно в `docs/schema.md`, розділ «Стратегія індексування».

### 6.6. Нормалізація
Схема перебуває у 3НФ. Окремо виділено:
- `user_deletion` — стан м'якого видалення;
- `user_favorite` — зв'язок M:N;
- `photo_venue`, `photo_review` — замість кількох необов'язкових FK у `photo`;
- `report_review`, `report_comment`, `report_venue` — замість кількох необов'язкових FK у `report`.

## 7. Функціональні вимоги: заклади й модерація

### 7.1. Запропонувати заклад ✅
`proposeVenue(input)`

**Вхід:** `cityId`, `createdBy`, `name`, `description`, `address`, `latitude`, `longitude`, `phone`, `website`, `typeIds[]`, `featureIds[]`, `hours[]`, `menu[]`.

**Валідація:** непорожня назва; широта −90…90; довгота −180…180; дні тижня 1–7 без повторів; невід'ємні ціни.

**Транзакція:** перевірка міста → `venue` (статус `pending`) → типи → особливості → години → меню.

**Результат:** заклад разом із меню та годинами роботи.

**Помилки:** `ValidationError`, `NotFoundError` (місто), `ForeignKeyError` (тип, особливість, автор). За будь-якої помилки відбувається ROLLBACK.

### 7.2. Модерація закладу ⬜
- Модератор схвалює або відхиляє заклад зі статусом `pending`.
- В одній транзакції змінюється `venue.status` і створюється `moderation_action`.
- Захист від одночасної модерації: `UPDATE ... WHERE status = 'pending'` або `SELECT ... FOR UPDATE`.
- Повторна модерація дає `ConflictError`, брак прав — `ForbiddenError`.

### 7.3. Видалення відхиленого закладу ⬜
- Жорстке видалення лише для статусу `rejected`.
- Меню, години, типи, особливості та інші залежні рядки видаляються каскадно.
- Спершу в тій самій транзакції видаляються фото закладу та пов'язані з ним скарги (див. 6.4).

### 7.4. Вибірки ⬜
- Заклади міста: фільтр за статусом, сортування, пагінація.
- Сторінка закладу з меню.

### 7.5. Аналітика: рейтинг закладів у місті ✅
`venueRatingByCity()`

- Враховує схвалені заклади та видимі відгуки.
- CTE, `AVG`, `COUNT`, `RANK() OVER (PARTITION BY city ORDER BY avg_rating DESC)`.
- Поля: `city`, `venue`, `avg_rating`, `reviews`, `rank_in_city`.

## 8. Функціональні вимоги: відгуки й коментарі

### 8.1. Створити відгук із фото ✅
`createReviewWithPhotos(input)`

**Вхід:** `venueId`, `userId`, `rating`, `text`, `visitedOn`, `photoUrls[]`.

**Валідація:**
- `rating` — ціле число 1–10;
- `text` непорожній;
- `visitedOn` — коректна дата `YYYY-MM-DD`, не в майбутньому;
- не більше 10 фото, URL з `http://` або `https://`, без повторів.

**Транзакція:** заклад існує та має статус `approved` → автор існує та не видалений → `review` → `photo` → `photo_review`.

**Результат:** відгук із масивом фото.

**Помилки:** `ValidationError`, `NotFoundError`, `ForbiddenError`, `ConflictError` (повторний відгук на той самий заклад).

### 8.2. Редагувати відгук ✅
`editReview(input)`

- Вхід: `reviewId`, `userId`, `expectedUpdatedAt` і хоча б одне з `rating`, `text`, `visitedOn`.
- Редагує лише автор, який не видалений.
- Прихований відгук редагувати не можна.
- **Оптимістичне блокування:** оновлення з умовою на `review_id` та `updated_at`; 0 змінених рядків дає `ConflictError`.

### 8.3. Видалити відгук ✅
`deleteReview({ reviewId, userId })`

- Дозволено автору, модератору або адміністратору.
- **Песимістичне блокування:** `forUpdate()`.
- Порядок: скарги на відгук і коментарі → фото → відгук (коментарі видаляються каскадно).
- Результат: `{ reviewId, comments, photos, reports }`.

### 8.4. Останні відгуки закладу ✅
`latestVenueReviews(venueId, { limit, offset })`

- Лише видимі, сортування `created_at DESC, review_id DESC`.
- `limit` 1–50 (типово 10), `offset >= 0` (типово 0).
- Результат: `{ total, limit, offset, items }`, у кожному елементі є ім'я автора без чутливих даних.

### 8.5. Обрані заклади користувача ✅
`userFavorites(userId, { limit, offset })`

Поля: `venueId`, `name`, `address`, `status`, `addedAt`. Нові записи першими.

### 8.6. Аналітика: оцінка по місяцях ✅
`monthlyRatingTrend(venueId?)`

- Лише видимі відгуки схвалених закладів.
- Місяць визначається за часовим поясом `Europe/Kyiv`.
- CTE, `DATE_TRUNC`, `AVG`, `COUNT`, `LAG() OVER (PARTITION BY venue_id)`.
- Поля: `venue_id`, `venue`, `month`, `reviews`, `avg_rating`, `prev_avg`, `change`.

## 9. Функціональні вимоги: власники, реклама, акаунти

### 9.1. Створити рекламну кампанію ✅
`createPromotion(input)`

**Вхід:** `venueId`, `userId`, `type?` (типово `featured`), `title`, `description`, `imageUrl`, `startsAt`, `endsAt`.

**Валідація:** додатні цілі `venueId` і `userId`; непорожні `title` і `description`; `imageUrl` з `http://` або `https://`; `type` лише `featured` або `offer`; коректні дати; `endsAt >= startsAt`.

**Транзакція:** заклад існує → автор існує та не видалений → автор є в `venue_staff` закладу (власник або менеджер) → `promotion` (статус `draft`) → перший рядок `promotion_stat` (`stat_date` за `Europe/Kyiv`, `impressions = 0`, `clicks = 0`).

**Результат:** кампанія з масивом `stats` з одним рядком.

**Помилки:** `ValidationError`, `NotFoundError` (заклад, користувач), `ForbiddenError` (не персонал закладу, видалений користувач). За будь-якої помилки відбувається ROLLBACK.

### 9.2. Схвалити заявку на володіння ✅
`approveVenueClaim({ claimId, reviewerId, note? })`

- **Песимістичне блокування:** `forUpdate()` на заявці, паралельний виклик чекає на COMMIT і бачить уже новий статус.
- Заявка має бути у статусі `pending`, інакше `ConflictError`.
- Рецензент існує, не видалений і має роль `moderator` або `admin`, інакше `ForbiddenError`.
- В одній транзакції: статус заявки та дані перевірки (`reviewed_by`, `reviewed_at`, `review_note`) → власник у `venue_staff` (якщо заявник уже менеджер, роль підвищується до `owner`) → відхилення інших `pending`-заявок на цей заклад.
- Результат: `{ claim, ownerId, rejectedClaims }`.

### 9.3. М'яке видалення акаунта ✅
`softDeleteUser(userId)`

- Додається рядок у `user_deletion`, дані в `users` зберігаються.
- Неіснуючий користувач дає `NotFoundError`, повторне видалення — `ConflictError` (PK `user_deletion`).
- Видалені користувачі виключаються зі сценаріїв 9.1, 9.2 та вибірки `venueStaff`.
- Результат: `{ userId, deletedAt }`.

### 9.4. Вибірки ✅
- `activePromotionsByCity(cityId, { limit, offset })`: акції зі статусом `active` схвалених закладів міста в межах дат (`starts_at <= NOW() <= ends_at`), сортування `starts_at DESC, promotion_id DESC`, `limit` 1–50 (типово 10), результат `{ total, limit, offset, items }`.
- `venueStaff(venueId)`: персонал закладу (`user_id`, `display_name`, `role`, `added_at`) без email і хешу пароля, власник першим, видалені користувачі виключені; для неіснуючого закладу `NotFoundError`.

### 9.5. Аналітика: CTR акцій ✅
`promotionCtrByVenue(minImpressions = 100)`

- Лише схвалені заклади.
- CTE, `SUM(clicks) / SUM(impressions)` по закладах, `GROUP BY`, `HAVING SUM(impressions) >= minImpressions`, `RANK() OVER (ORDER BY ctr DESC)`.
- Захист від ділення на нуль: `NULLIF` і `COALESCE`.
- Поля: `venue_id`, `venue`, `impressions`, `clicks`, `ctr`, `ctr_rank`.

## 10. Спільні модулі

### 10.1. Транзакції
`withTransaction(async (tx) => ...)` з `src/shared/tx.ts` виконує COMMIT або ROLLBACK і перетворює помилки БД. Усередині використовується лише `tx`, а не `db`.

### 10.2. Прямий SQL
`sql(text, params)` з `src/shared/sql.ts`. Значення передаються тільки через `$1, $2, ...`. Функція використовує окремий пул з'єднань, тому не бере участі в транзакціях ORM.

### 10.3. Помилки

| Помилка | Код | Джерело |
|---|---|---|
| `ValidationError` | VALIDATION | Валідація, SQLSTATE 23514 і 23502, тригери |
| `NotFoundError` | NOT_FOUND | Сутність відсутня |
| `ConflictError` | CONFLICT | 23505, 40001, 40P01, застаріла версія |
| `ForeignKeyError` | FOREIGN_KEY | 23503 |
| `ForbiddenError` | FORBIDDEN | Брак прав, видалений користувач |

## 11. Нефункціональні вимоги

| Вимога | Забезпечення |
|---|---|
| Цілісність | PK, FK, UNIQUE, CHECK, тригери |
| Атомарність | Багатокрокові зміни в одній транзакції |
| Конкурентність | Оптимістичне та песимістичне блокування |
| Безпека | Параметризовані запити; `.env` не потрапляє в Git |
| Відтворюваність | Docker Compose, `npm ci`, міграції, сід |
| Підтримуваність | Строгий TypeScript, зрізи, спільні утиліти |

**Правила типів ORM:** `price`, `visitedOn`, `opensAt`, `closesAt`, `statDate` — рядки; поля `timestamptz` — `Date`.

**Зміни схеми:** лише новим файлом у `migrations/`; `prisma migrate dev` не використовується.

## 12. Розгортання

### 12.1. Сервіси Docker Compose

| Сервіс | Призначення | Порт |
|---|---|---|
| `db` | PostgreSQL з volume `pgdata` і healthcheck | 5432 |
| `pgadmin` | Адміністрування БД, volume `pgadmin_data` | 8080 |
| `app` | Міграції → сід → демо | — |
| `tests` | Тести (профіль `test`) | — |

### 12.2. Змінні середовища
`DATABASE_URL` — основна база `shawarmap_db`; `TEST_DATABASE_URL` — тестова `shawarmap_test`. Зразок міститься в `.env.example`.

### 12.3. Запуск
```bash
cp .env.example .env
docker compose up --build
docker compose run --rm tests
```

Локально:
```bash
npm ci
docker compose up -d db
npm run db:migrate
npm run db:seed
npm run demo
```

Якщо порт 5432 зайнятий локальним PostgreSQL, підключення йде до нього, а не до контейнера, і з'являється `password authentication failed`. Тоді треба зупинити локальну службу.

### 12.4. Команди npm

| Команда | Дія |
|---|---|
| `build` | Компіляція TypeScript |
| `typecheck` | Перевірка типів |
| `contract:emit` | Генерація контракту Prisma |
| `db:migrate` | Застосування міграцій |
| `db:seed` | Завантаження демо-даних |
| `demo` | Демонстрація |
| `test`, `test:unit`, `test:watch`, `test:coverage` | Тестування |

### 12.5. Міграції та сід
- `scripts/migrate.ts` застосовує нові файли `migrations/*.sql` за абеткою, кожен у власній транзакції, веде облік у `schema_migrations` і підписує базу (`prisma db sign`).
- `scripts/seed.ts` в одній транзакції очищає таблиці та завантажує `seed/seed.sql`.

## 13. Тестування

Інтеграційні тести працюють з окремою базою, яка створюється й мігрується автоматично. Перед кожним тестом таблиці очищаються. Файли виконуються послідовно, тайм-аут тесту — 20 с.

| Файл | Що перевіряє |
|---|---|
| `integration/schema.test.ts` | Кількість таблиць, тригерів, CHECK; роботу відкладеного тригера |
| `integration/tx.test.ts` | COMMIT, ROLLBACK, `ConflictError` |
| `integration/venues.test.ts` | Створення закладу, відкат, валідацію, модерацію (зокрема паралельну), права, видалення відхиленого закладу з фото/скаргами, розділення по сторінках та сторінку з меню |
| `integration/venues-analytics.test.ts` | Рейтинг у місті |
| `integration/reviews.test.ts` | Створення, редагування, видалення, права, паралельні зміни |
| `integration/reviews-repository.test.ts` | Фільтри, сортування, пагінацію |
| `integration/reviews-analytics.test.ts` | Місяці, `LAG`, часовий пояс |
| `integration/business.test.ts` | Кампанії, схвалення заявок (включно з паралельним), м'яке видалення, права, відкат |
| `integration/business-repository.test.ts` | Активні акції (фільтри, пагінація), персонал закладу |
| `integration/business-analytics.test.ts` | CTR, `HAVING`, ранг, нульові покази |
| `unit/errors.test.ts` | Перетворення помилок |
| `unit/reviews-validators.test.ts` | Валідатори відгуків |
| `unit/business-validators.test.ts` | Валідатори кампаній і заявок |

**Вимоги:** покриття бізнес-логіки не менше 70%; для кожного сценарію є успішний і помилковий тест; усі тести проходять.

**Поточний стан:** 13 файлів і 95 тестів пройшли. За звітом V8 покриття операторів становить 93,01% загалом і 86,54% для `src/venues`; покриття гілок — 84,59% загалом і 72,44% для `src/venues`.

**Перший запуск Compose:** перевірено командою `podman compose -p shawarmap-first-run up --build -d` на новому окремому volume `shawarmap-first-run_pgdata`. PostgreSQL створив чисту базу; міграція `initial_schema.sql`, сід і демо завершилися успішно, контейнер `app` вийшов із кодом 0. Тимчасові контейнери зупинені без видалення volume, попередній контейнер бази відновлено.

## 14. Структура проєкту

```
shawarmap/
├── course-work/course_work.md   умови курсової (не змінюється)
├── labs/                        лабораторні (не змінюються)
├── docs/
│   ├── CONTRIBUTIONS.md
│   ├── orm-cheatsheet.md
│   ├── queries.md
│   └── schema.md
├── init-scripts/                create_3nf.sql, example_data_3nf.sql
├── migrations/                  001_initial_schema.sql, 002_add_indexes.sql
├── scripts/                     db.ts, migrate.ts, seed.ts
├── seed/seed.sql
├── src/
│   ├── business/                index, validators, service, repository, analytics, demo
│   ├── prisma/                  contract.prisma, contract.json, contract.d.ts, db.ts
│   ├── reviews/                 index, validators, service, repository, analytics, demo
│   ├── shared/                  errors, sql, tx
│   ├── venues/                  index, validators, service, analytics, demo
│   ├── demo.ts
│   └── spike.ts                 експериментальні перевірки ORM
├── test/
│   ├── helpers/                 db.ts, factories.ts
│   ├── integration/
│   ├── unit/
│   ├── global-setup.ts
│   └── setup.ts
├── .env.example, .gitignore, .dockerignore, .gitattributes
├── Dockerfile, docker-compose.yml
├── package.json, package-lock.json
├── prisma.config.ts, tsconfig.json, vitest.config.ts
└── README.md
```

## 15. Документація

| Документ | Вміст |
|---|---|
| `README.md` | Опис, команда, стек, запуск, тести, структура, приклади |
| `docs/schema.md` | ER-діаграма, таблиці, індекси, рішення щодо дизайну |
| `docs/queries.md` | Аналітичні запити: питання, SQL, пояснення, приклад виводу |
| `docs/CONTRIBUTIONS.md` | Внесок учасників |
| `docs/orm-cheatsheet.md` | Шпаргалка по ORM |

## 16. Стан реалізації

| Вимога на учасника | Олег | Андрій | Роман |
|---|---|---|---|
| Створення | ✅ | ✅ | ✅ |
| Оновлення | ✅ | ✅ | ✅ |
| Видалення | ✅ | ✅ | ✅ |
| 2 прості SELECT | ✅ | ✅ | ✅ |
| Аналітика | ✅ | ✅ | ✅ |
| Тести | ✅ | ✅ | ✅ |
| Демо | ✅ | ✅ | ✅ |


## 17. Відомі обмеження

- Немає сценаріїв створення коментарів, керування обраним і створення чи обробки скарг: ці таблиці наповнюються демо-даними.
- `proposeVenue` не перевіряє, чи видалений автор, і не повертає типи та особливості закладу.
- `venueRatingByCity` групує рейтинг за назвою міста, тому однойменні міста об'єднаються.
- Оптимістичне блокування порівнює час з точністю до мілісекунд: відгук, створений прямим SQL із `NOW()`, може завжди давати `ConflictError`.
- Немає сценаріїв створення заявок на володіння та зміни статусу кампаній (`pending`, `active`, `ended`): статус `active` і самі заявки з'являються лише з демо-даних; нові кампанії створюються зі статусом `draft`.
- Обробка заявок на володіння дозволена лише модератору й адміністратору; це припущення, у початковій специфікації воно не було прописане.
- `createPromotion` не вимагає статусу `approved` для закладу.
- `softDeleteUser` лише додає рядок у `user_deletion`, запис у `users` не змінюється; фільтрація видалених користувачів зроблена в `business` та `reviews`, але не в усіх можливих запитах.
- Вибірки `src/business` написані через `sql()` (окремий пул), тому не можуть виконуватися всередині транзакції ORM.
- Демо `src/business/demo.ts` створює тимчасові дані й прибирає їх, але лічильники послідовностей (`promotion_id`, `venue_claim_id`) після кожного запуску зростають.

## 18. Критерії приймання

1. `docker compose up --build` на чистому середовищі застосовує міграції, завантажує дані та виконує демо. Для зрізу `src/business` підтверджено: `app` завершується з кодом 0.
2. Усі тести проходять, покриття бізнес-логіки не менше 70%.
3. Кожен учасник має всі обов'язкові сценарії з тестами.
4. Помилка всередині транзакції не залишає часткових змін.
5. Немає SQL-запитів із конкатенацією користувацьких значень.
6. Документація заповнена та відповідає коду.