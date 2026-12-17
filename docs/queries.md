# Запити

Для кожного аналітичного запиту: бізнес-питання, SQL, пояснення, приклад виводу. Приклад виводу вставляйте з реального запуску (`npm run demo` або тест), не вигадуйте.

Усі запити виконуються через `sql(text, params)` з `src/shared/sql.ts` (параметризовано).

## Заклади й модерація (Олег)

### Запит 1: Рейтинг закладів усередині міста

**Бізнес-питання:** які заклади найкращі в кожному місті за середньою оцінкою відгуків?

**Файл:** `src/venues/analytics.ts`, функція `venueRatingByCity`

**SQL-запит:**

```sql
WITH stats AS (
  SELECT v.venue_id, v.name AS venue, c.name AS city,
         ROUND(AVG(r.rating)::numeric, 2)::float AS avg_rating,
         COUNT(r.review_id)::int AS reviews
  FROM venue v
  JOIN city c ON c.city_id = v.city_id
  JOIN review r ON r.venue_id = v.venue_id AND r.status = 'visible'
  WHERE v.status = 'approved'
  GROUP BY v.venue_id, v.name, c.name
)
SELECT city, venue, avg_rating, reviews,
       RANK() OVER (PARTITION BY city ORDER BY avg_rating DESC)::int AS rank_in_city
FROM stats
ORDER BY city, rank_in_city;
```

**Пояснення:**
- CTE `stats` об'єднує `venue`, `city`, `review` (3 таблиці) і рахує середню оцінку та кількість відгуків
- враховуються лише схвалені заклади й видимі відгуки
- віконна функція `RANK() OVER (PARTITION BY city ...)` нумерує заклади всередині кожного міста
- каст `::float` і `::int` потрібен, бо драйвер повертає `numeric` і `bigint` рядками

**Приклад виводу:**

| city | venue | avg_rating | reviews | rank_in_city |
|---|---|---|---|---|
| Дніпро | Дніпровський рулет | 6.5 | 2 | 1 |
| Київ | Київський буріто | 7.5 | 2 | 1 |
| Київ | Буріто біля метро | 7.5 | 2 | 1 |
| Київ | Шаурма на Подолі | 7 | 5 | 3 |
| Львів | Львівський лаваш | 5 | 5 | 1 |
| Львів | Львівська хвиля | 4.5 | 2 | 2 |
| Одеса | Причал | 7.67 | 3 | 1 |
| Харків | Слобожанська шаурма | 5.5 | 2 | 1 |
| Харків | Харківський донер | 5.5 | 2 | 1 |

## Відгуки й коментарі (Андрій)

### Запит: середня оцінка закладу по місяцях

**Бізнес-питання:** як змінюється середня оцінка закладу від місяця до місяця: заклад стає кращим чи гіршим?

**Файл:** `src/reviews/analytics.ts`, функція `monthlyRatingTrend(venueId?)`

**SQL-запит:**

```sql
WITH monthly AS (
  SELECT r.venue_id, v.name AS venue,
         DATE_TRUNC('month', r.created_at AT TIME ZONE 'Europe/Kyiv') AS month_start,
         COUNT(*)::int AS reviews,
         ROUND(AVG(r.rating)::numeric, 2) AS avg_rating
  FROM review r
  JOIN venue v ON v.venue_id = r.venue_id
  WHERE r.status = 'visible' AND v.status = 'approved'
    AND ($1::int IS NULL OR r.venue_id = $1::int)
  GROUP BY r.venue_id, v.name, month_start
)
SELECT venue_id, venue, TO_CHAR(month_start, 'YYYY-MM') AS month, reviews,
       avg_rating::float AS avg_rating,
       (LAG(avg_rating) OVER w)::float AS prev_avg,
       (avg_rating - LAG(avg_rating) OVER w)::float AS change
FROM monthly
WINDOW w AS (PARTITION BY venue_id ORDER BY month_start)
ORDER BY venue_id, month_start;
```

**Пояснення:**
- CTE `monthly` об'єднує `review` і `venue` та групує видимі відгуки схвалених закладів по закладу й місяцю; `DATE_TRUNC('month', ...)` обрізає дату до першого числа місяця
- місяць береться за київським часом (`AT TIME ZONE 'Europe/Kyiv'`), інакше відгук о 00:30 першого числа потрапив би в попередній місяць через UTC
- `LAG(avg_rating) OVER w` повертає середню оцінку попереднього місяця того самого закладу; `PARTITION BY venue_id` не дає LAG перескочити на інший заклад
- `change` це різниця з попереднім місяцем; для першого місяця закладу `prev_avg` і `change` дорівнюють `NULL`
- параметр `$1` необов'язковий: `NULL` повертає всі заклади, число лише один заклад
- каст `::float` і `::int` потрібен, бо драйвер повертає `numeric` і `bigint` рядками

**Приклад виводу:** `npm run db:seed`, потім `monthlyRatingTrend()`; скорочено, показані заклади 1, 2, 3 і 15 (усього 18 рядків)

| venue_id | venue | month | reviews | avg_rating | prev_avg | change |
|---|---|---|---|---|---|---|
| 1 | Шаурма на Подолі | 2026-03 | 2 | 5.5 | null | null |
| 1 | Шаурма на Подолі | 2026-04 | 2 | 7.5 | 5.5 | 2 |
| 1 | Шаурма на Подолі | 2026-05 | 1 | 9 | 7.5 | 1.5 |
| 2 | Львівський лаваш | 2026-03 | 2 | 6.5 | null | null |
| 2 | Львівський лаваш | 2026-04 | 1 | 5 | 6.5 | -1.5 |
| 2 | Львівський лаваш | 2026-05 | 2 | 3.5 | 5 | -1.5 |
| 3 | Причал | 2026-03 | 2 | 7.5 | null | null |
| 3 | Причал | 2026-04 | 1 | 8 | 7.5 | 0.5 |
| 15 | Львівська хвиля | 2026-03 | 1 | 8 | null | null |
| 15 | Львівська хвиля | 2026-04 | 1 | 1 | 8 | -7 |

Заклад 1 покращується (+2, +1.5), заклад 2 погіршується (-1.5 двічі), у закладу 15 різке падіння на 7 балів.

### Інші сценарії зрізу

| Що | Функція | Як зроблено |
|---|---|---|
| Створення | `createReviewWithPhotos` (`service.ts`) | одна транзакція: перевірка закладу (`approved`) і автора (не в `USER_DELETION`), `REVIEW`, `PHOTO`, `PHOTO_REVIEW`; повторний відгук на той самий заклад ловить `UNIQUE (venue_id, user_id)` і дає `ConflictError`, фото не лишаються |
| Оновлення | `editReview` (`service.ts`) | оптимістичне блокування: `UPDATE ... WHERE review_id = $1 AND updated_at = $2` через `updateAndCount`, `0` рядків означає, що відгук уже хтось змінив (`ConflictError`) |
| Видалення | `deleteReview` (`service.ts`) | автор або модератор; рядок блокується `FOR UPDATE`, далі видаляються скарги на відгук і його коментарі та фото відгуку, потім сам відгук (коментарі йдуть каскадом); без цього порядку відкладені тригери «exactly one target» відкотять транзакцію |
| SELECT | `latestVenueReviews` (`repository.ts`) | видимі відгуки закладу, нові першими (`created_at DESC, review_id DESC`), `limit/offset` і загальна кількість |
| SELECT | `userFavorites` (`repository.ts`) | обрані заклади користувача з назвою й адресою, нові першими, з пагінацією |

## Власники, реклама, акаунти (Роман)

### Запит: CTR акцій по закладах

**Бізнес-питання:** які заклади отримують найбільше кліків на кожен показ своїх акцій, якщо відкинути заклади з малою кількістю показів?

**Файл:** `src/business/analytics.ts`, функція `promotionCtrByVenue(minImpressions = 100)`

**SQL-запит:**

```sql
WITH per_venue AS (
  SELECT v.venue_id, v.name AS venue,
         SUM(ps.impressions) AS impressions,
         SUM(ps.clicks)      AS clicks
  FROM promotion_stat ps
  JOIN promotion p ON p.promotion_id = ps.promotion_id
  JOIN venue v     ON v.venue_id = p.venue_id
  WHERE v.status = 'approved'
  GROUP BY v.venue_id, v.name
  HAVING SUM(ps.impressions) >= $1
),
with_ctr AS (
  SELECT venue_id, venue, impressions, clicks,
         ROUND(clicks::numeric / NULLIF(impressions, 0), 4) AS ctr
  FROM per_venue
)
SELECT venue_id, venue,
       impressions::int AS impressions,
       clicks::int AS clicks,
       COALESCE(ctr, 0)::float8 AS ctr,
       RANK() OVER (ORDER BY ctr DESC NULLS LAST)::int AS ctr_rank
FROM with_ctr
ORDER BY ctr_rank, venue;
```

**Пояснення:**
- CTE `per_venue` об'єднує `promotion_stat`, `promotion` і `venue` (3 таблиці) та сумує показы й кліки всіх кампаній закладу за всі дні
- враховуються лише схвалені заклади
- `HAVING` відсікає заклади, у яких показів менше за поріг `$1`, бо CTR на малій вибірці нерепрезентативний
- `NULLIF(impressions, 0)` захищає від ділення на нуль, `COALESCE` перетворює такий результат на 0
- віконна функція `RANK() OVER (ORDER BY ctr DESC)` дає однаковий ранг закладам з однаковим CTR
- каст `::int` і `::float8` потрібен, бо драйвер повертає `numeric` і `bigint` рядками

**Приклад виводу:** `npm run demo`, крок 7 блоку «Owners, promotions, accounts»

| venue_id | venue | impressions | clicks | ctr | ctr_rank |
|---|---|---|---|---|---|
| 1 | Шаурма на Подолі | 4190 | 284 | 0.0678 | 1 |
| 2 | Львівський лаваш | 2080 | 114 | 0.0548 | 2 |
| 6 | Харківський донер | 1790 | 97 | 0.0542 | 3 |
| 10 | Одеський донер | 760 | 40 | 0.0526 | 4 |
| 8 | Буріто біля метро | 540 | 27 | 0.05 | 5 |
| 3 | Причал | 650 | 32 | 0.0492 | 6 |

Заклад 1 попереду з CTR 6,78%, а заклади 8 і 3 майже порівну близько 5%.

### Інші сценарії зрізу

| Що | Функція | Як зроблено |
|---|---|---|
| Створення | `createPromotion` (`service.ts`) | одна транзакція: перевірка закладу й автора (не в `USER_DELETION`), наявність автора в `VENUE_STAFF` (власник або менеджер), `PROMOTION` зі статусом `draft`, перший рядок `PROMOTION_STAT` з нулями |
| Оновлення | `approveVenueClaim` (`service.ts`) | песимістичне блокування заявки `FOR UPDATE`; в одній транзакції статус заявки й дані перевірки, власник у `VENUE_STAFF` (менеджера підвищує до `owner`), відхилення інших `pending`-заявок на цей заклад; повторна обробка дає `ConflictError`, не модератор дає `ForbiddenError` |
| Видалення | `softDeleteUser` (`service.ts`) | рядок у `USER_DELETION`, дані в `USERS` лишаються; повторне видалення ловить PK і дає `ConflictError` |
| SELECT | `activePromotionsByCity` (`repository.ts`) | активні акції схвалених закладів міста в межах дат, нові першими, `limit/offset` і загальна кількість через `COUNT(*) OVER()` |
| SELECT | `venueStaff` (`repository.ts`) | персонал закладу без email і хешу пароля, власник першим, видалені користувачі виключені |