# Лабораторна робота 4: аналітичні SQL-запити (OLAP)

Запити до бази Shawarmap зі схемою і даними лабораторної 2 ([create.sql](../2%20-%20DDL/create.sql), [example_data.sql](../2%20-%20DDL/example_data.sql)). Усі запити лежать у [olap.sql](olap.sql). Вони лише читають дані, тож порядок виконання не важливий.

## Запуск

```shell
createdb -U postgres shawarmap
psql -U postgres -d shawarmap -v ON_ERROR_STOP=1 -f "../2 - DDL/create.sql" -f "../2 - DDL/example_data.sql"
psql -U postgres -d shawarmap -f olap.sql
```

Результати нижче отримано саме на цих даних, без запуску `oltp.sql` з лабораторної 3: він змінює дані, і результати були б іншими.

## Відповідність вимогам

| Вимога | Запити |
|---|---|
| Агрегатні функції (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), щонайменше 4 | 1, 2, 3, 4, 5, 6, 9, 10, 12, 13, 14, 15 |
| `GROUP BY` | 4, 5, 6, 9, 10, 13, 14, 15 |
| `HAVING` | 6, 13 |
| Різні типи JOIN, щонайменше 3 | 7 (`INNER`), 8 (`LEFT`), 9 (`RIGHT`), 10 (`CROSS` + `LEFT`) |
| Підзапити, щонайменше 3 | 11 (у `WHERE`), 12 (у `SELECT`), 13 (у `HAVING`) |
| Агрегація по кількох таблицях | 14 (3 таблиці), 15 (4 таблиці) |

## Базова агрегація

### 1. Загальна статистика відгуків

Рахує видимі відгуки та їхню середню, мінімальну й максимальну оцінку. Прихований відгук 5 відфільтровано через `WHERE`, бо користувачі його не бачать.

```sql
SELECT COUNT(*) AS reviews_count,
    ROUND(AVG(rating), 2) AS avg_rating,
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating
FROM review
WHERE status = 'visible';
```

| reviews_count | avg_rating | min_rating | max_rating |
|---:|---:|---:|---:|
| 4 | 8.00 | 6 | 10 |

### 2. Сумарна ефективність реклами

Сумує покази й кліки за всі дні всіх кампаній і рахує загальний CTR (частку кліків від показів). `100.0` робить ділення дробовим, інакше цілочисельне ділення дало б 0.

```sql
SELECT SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    ROUND(100.0 * SUM(clicks) / SUM(impressions), 2) AS ctr_percent
FROM promotion_stat;
```

| total_impressions | total_clicks | ctr_percent |
|---:|---:|---:|
| 3660 | 232 | 6.34 |

### 3. Ціни доступних позицій меню

Показує діапазон і середню ціну позицій, які зараз можна замовити. «Комбо дня» за 210 грн недоступне (`is_available = false`), тому в розрахунок не входить.

```sql
SELECT COUNT(*) AS items_count,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS avg_price
FROM menu_item
WHERE is_available;
```

| items_count | min_price | max_price | avg_price |
|---:|---:|---:|---:|
| 4 | 145.00 | 190.00 | 163.75 |

## Групування

### 4. Заклади за статусом модерації

Групує заклади за статусом і рахує кількість у кожній групі. Так модератор бачить, скільки заявок ще чекає на перевірку.

```sql
SELECT status,
    COUNT(*) AS venues_count
FROM venue
GROUP BY status
ORDER BY venues_count DESC, status;
```

| status | venues_count |
|---|---:|
| approved | 3 |
| pending | 1 |
| rejected | 1 |

### 5. Відгуки й середня оцінка кожного закладу

Групує видимі відгуки за закладом, рахує їх кількість і середню оцінку, сортує від найкращої оцінки. Заклади 4 і 5 сюди не потрапляють, бо в них немає відгуків. Як показати й такі заклади, видно в запитах 8 і 12.

```sql
SELECT venue_id,
    COUNT(*) AS reviews_count,
    ROUND(AVG(rating), 2) AS avg_rating
FROM review
WHERE status = 'visible'
GROUP BY venue_id
ORDER BY avg_rating DESC;
```

| venue_id | reviews_count | avg_rating |
|---:|---:|---:|
| 2 | 1 | 10.00 |
| 1 | 2 | 8.00 |
| 3 | 1 | 6.00 |

## Фільтрування груп

### 6. Заклади з більш ніж одним видимим відгуком

Той самий запит, що й 5, але `HAVING` лишає тільки групи з кількістю відгуків більше 1. `WHERE` відкидає окремі рядки до групування (прихований відгук), а `HAVING` — цілі групи після нього. У закладу 3 теж два відгуки, але один прихований, тому він не проходить умову.

```sql
SELECT venue_id,
    COUNT(*) AS reviews_count
FROM review
WHERE status = 'visible'
GROUP BY venue_id
HAVING COUNT(*) > 1;
```

| venue_id | reviews_count |
|---:|---:|
| 1 | 2 |

## JOIN

### 7. INNER JOIN: заклади з містом і областю

З'єднує заклади з довідником міст за `city_id`. `INNER JOIN` повертає лише пари, де збіг є з обох боків. Тут він є для всіх 5 закладів, бо `city_id` має `NOT NULL` і зовнішній ключ.

```sql
SELECT v.name AS venue,
    v.status,
    c.name AS city,
    c.region
FROM venue v
    INNER JOIN city c ON c.city_id = v.city_id
ORDER BY c.name, v.name;
```

| venue | status | city | region |
|---|---|---|---|
| Зелений лаваш | pending | Київ | Київська область |
| Шаурма на Подолі | approved | Київ | Київська область |
| Львівський лаваш | approved | Львів | Львівська область |
| Нічний гриль | rejected | Львів | Львівська область |
| Причал | approved | Одеса | Одеська область |

### 8. LEFT JOIN: заклади без відгуків

`LEFT JOIN` залишає всі заклади. Якщо відгуку немає, стовпці відгуку заповнюються `NULL`, і умова `r.review_id IS NULL` залишає саме такі заклади. Це заклади, які ще чекають модерації або відхилені.

```sql
SELECT v.venue_id,
    v.name AS venue,
    v.status
FROM venue v
    LEFT JOIN review r ON r.venue_id = v.venue_id
WHERE r.review_id IS NULL
ORDER BY v.venue_id;
```

| venue_id | venue | status |
|---:|---|---|
| 4 | Зелений лаваш | pending |
| 5 | Нічний гриль | rejected |

### 9. RIGHT JOIN: активність користувачів

`RIGHT JOIN` залишає всі рядки правої таблиці `users`, навіть якщо в `review` для них нічого немає. `COUNT(r.review_id)` рахує лише непорожні значення, тому користувачі без відгуків отримують 0, а не 1. Прихований відгук 5 не має автора і ні до кого не зараховується.

```sql
SELECT u.display_name,
    u.role,
    COUNT(r.review_id) AS reviews_count
FROM review r
    RIGHT JOIN users u ON u.user_id = r.user_id
GROUP BY u.user_id, u.display_name, u.role
ORDER BY reviews_count DESC, u.user_id;
```

| display_name | role | reviews_count |
|---|---|---:|
| Олена | user | 1 |
| Тарас | user | 1 |
| Андрій | user | 1 |
| Софія | user | 1 |
| Марта | moderator | 0 |
| Адміністратор | admin | 0 |
| Ірина | user | 0 |
| Видалений користувач | user | 0 |

### 10. CROSS JOIN: типи закладів по містах

`CROSS JOIN` утворює всі пари «місто × тип закладу» (3 × 4 = 12), навіть ті, яких у даних немає. Потім `LEFT JOIN` підтягує заклади цього типу в цьому місті. Так у таблиці видно й нулі: наприклад, в Одесі немає жодної шаурмічної.

```sql
SELECT c.name AS city,
    t.name AS venue_type,
    COUNT(v.venue_id) AS venues_count
FROM city c
    CROSS JOIN venue_type t
    LEFT JOIN venue_venue_type vt ON vt.venue_type_id = t.venue_type_id
    LEFT JOIN venue v ON v.venue_id = vt.venue_id
    AND v.city_id = c.city_id
GROUP BY c.name, t.name
ORDER BY c.name, t.name;
```

| city | venue_type | venues_count |
|---|---|---:|
| Київ | Вулична їжа | 1 |
| Київ | Кафе | 1 |
| Київ | Фастфуд | 0 |
| Київ | Шаурмічна | 1 |
| Львів | Вулична їжа | 1 |
| Львів | Кафе | 0 |
| Львів | Фастфуд | 0 |
| Львів | Шаурмічна | 1 |
| Одеса | Вулична їжа | 0 |
| Одеса | Кафе | 0 |
| Одеса | Фастфуд | 1 |
| Одеса | Шаурмічна | 0 |

## Підзапити

### 11. Підзапит у WHERE: позиції дорожчі за середню

Внутрішній запит один раз рахує середню ціну доступних позицій (163.75), а зовнішній відбирає доступні позиції, дорожчі за неї.

```sql
SELECT name,
    price
FROM menu_item
WHERE is_available
    AND price > (
        SELECT AVG(price)
        FROM menu_item
        WHERE is_available
    )
ORDER BY price DESC;
```

| name | price |
|---|---:|
| Лаваш із телятиною | 190.00 |
| Шаурма гостра | 165.00 |

### 12. Підзапити в SELECT: картка закладу

Для кожного закладу два корельовані підзапити рахують найдешевшу позицію меню та кількість видимих відгуків. Корельовані — тобто вони посилаються на `v.venue_id` зовнішнього запиту і виконуються для кожного закладу окремо. На відміну від запиту 5, тут є всі заклади. У «Нічного гриля» меню немає, тому ціна `NULL`. У «Зеленого лаваша» єдина позиція зараз недоступна, але вона все одно враховується, бо підзапит не фільтрує `is_available`.

```sql
SELECT v.name AS venue,
    (
        SELECT MIN(m.price)
        FROM menu_item m
        WHERE m.venue_id = v.venue_id
    ) AS cheapest_item,
    (
        SELECT COUNT(*)
        FROM review r
        WHERE r.venue_id = v.venue_id
            AND r.status = 'visible'
    ) AS visible_reviews
FROM venue v
ORDER BY v.venue_id;
```

| venue | cheapest_item | visible_reviews |
|---|---:|---:|
| Шаурма на Подолі | 155.00 | 2 |
| Львівський лаваш | 190.00 | 1 |
| Причал | 145.00 | 1 |
| Зелений лаваш | 210.00 | 0 |
| Нічний гриль | NULL | 0 |

### 13. Підзапит у HAVING: заклади вище середнього

Групує видимі відгуки за закладами і залишає ті, чия середня оцінка вища за загальну середню по всіх видимих відгуках (8.00, див. запит 1). «Шаурма на Подолі» має рівно 8.00, тому не проходить строгу умову `>`.

```sql
SELECT v.name AS venue,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM venue v
    JOIN review r ON r.venue_id = v.venue_id
WHERE r.status = 'visible'
GROUP BY v.venue_id, v.name
HAVING AVG(r.rating) > (
        SELECT AVG(rating)
        FROM review
        WHERE status = 'visible'
    );
```

| venue | avg_rating |
|---|---:|
| Львівський лаваш | 10.00 |

## Багатотаблична агрегація

### 14. Рейтинг міст

З'єднує три таблиці: міста, заклади й видимі відгуки. Умова на статус стоїть в `ON`, а не в `WHERE`, щоб місто без видимих відгуків не зникло з результату. `COUNT(DISTINCT v.venue_id)` потрібен, бо після з'єднання з відгуками заклад повторюється стільки разів, скільки в нього відгуків.

```sql
SELECT c.name AS city,
    COUNT(DISTINCT v.venue_id) AS venues_count,
    COUNT(r.review_id) AS visible_reviews,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM city c
    LEFT JOIN venue v ON v.city_id = c.city_id
    LEFT JOIN review r ON r.venue_id = v.venue_id
    AND r.status = 'visible'
GROUP BY c.city_id, c.name
ORDER BY avg_rating DESC NULLS LAST;
```

| city | venues_count | visible_reviews | avg_rating |
|---|---:|---:|---:|
| Львів | 2 | 1 | 10.00 |
| Київ | 2 | 2 | 8.00 |
| Одеса | 1 | 1 | 6.00 |

### 15. Ефективність рекламних кампаній

З'єднує чотири таблиці: кампанії, заклади, міста і щоденну статистику. Для кожної кампанії сумує покази й кліки та рахує CTR. Статистика приєднується через `LEFT JOIN`, щоб у звіт потрапила й кампанія 3, яку відхилили до показів. `COALESCE` замінює її порожні суми на 0, а `NULLIF` не дає поділити на нуль, тому її CTR — `NULL`.

```sql
SELECT p.promotion_id,
    v.name AS venue,
    c.name AS city,
    p.status,
    COALESCE(SUM(s.impressions), 0) AS impressions,
    COALESCE(SUM(s.clicks), 0) AS clicks,
    ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2) AS ctr_percent
FROM promotion p
    JOIN venue v ON v.venue_id = p.venue_id
    JOIN city c ON c.city_id = v.city_id
    LEFT JOIN promotion_stat s ON s.promotion_id = p.promotion_id
GROUP BY p.promotion_id, v.name, c.name, p.status
ORDER BY ctr_percent DESC NULLS LAST;
```

| promotion_id | venue | city | status | impressions | clicks | ctr_percent |
|---:|---|---|---|---:|---:|---:|
| 1 | Шаурма на Подолі | Київ | active | 2680 | 181 | 6.75 |
| 2 | Львівський лаваш | Львів | pending | 980 | 51 | 5.20 |
| 3 | Причал | Одеса | rejected | 0 | 0 | NULL |
