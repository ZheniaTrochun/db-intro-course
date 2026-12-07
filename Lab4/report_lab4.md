<div style="text-align: center; font-size: 22px; margin-top: 60px;">

Міністерство освіти і науки України

Національний технічний університет України

«Київський політехнічний інститут імені Ігоря Сікорського»

Факультет інформатики та обчислювальної техніки

Кафедра обчислювальної техніки

</div>

<div style="text-align: center; margin-top: 120px;">

<h1 style="font-size: 30px;">Лабораторна робота №4</h1>

<h2 style="font-size: 24px;">з дисципліни «Бази даних»</h2>

</div>

<div style="text-align: right; margin-top: 120px; font-size: 18px;">

<strong>Виконав:</strong><br>
Чакун Олександр<br>
студент групи ІМ-о51<br>
номер у списку групи: 18<br><br>

<strong>Перевірив:</strong><br>
Русінов В.В.

</div>

<div style="text-align: center; margin-top: 120px; font-size: 22px;">

Київ 2026

</div>

---

## Тема роботи

OLAP-запити та аналітична обробка даних у PostgreSQL.

---

## Мета роботи

Метою лабораторної роботи є отримання практичних навичок формування аналітичних SQL-запитів для бази даних VideoHub. У роботі використовуються агрегатні функції, групування даних, фільтрація агрегованих результатів, різні типи об'єднань таблиць та підзапити.

Аналітичні запити дозволяють не лише отримувати окремі записи з таблиць, а й формувати узагальнену інформацію, наприклад кількість відео, середню тривалість, кількість відео кожного користувача або дані, отримані шляхом об'єднання кількох таблиць.

---

## Вихідна база даних

У роботі використовується база даних VideoHub, створена в попередніх лабораторних роботах. Основними таблицями є:

- `users` — користувачі платформи;
- `videos` — відео, завантажені користувачами;
- `comments` — коментарі до відео;
- `video_likes` — вподобання користувачів;
- `subscriptions` — підписки користувачів на канали.

Під час виконання запитів база даних містила тестові дані, сформовані в попередніх лабораторних роботах.

---

## 1. Агрегатні функції COUNT, SUM, AVG, MIN, MAX

Перший запит використовується для отримання загальної статистики щодо тривалості відео. Функція `COUNT` визначає кількість записів, `SUM` обчислює сумарну тривалість усіх відео, `AVG` — середню тривалість, `MIN` — мінімальну, а `MAX` — максимальну.

```sql
SELECT
    COUNT(*) AS video_count,
    SUM(duration_seconds) AS total_duration_seconds,
    ROUND(AVG(duration_seconds), 2) AS avg_duration_seconds,
    MIN(duration_seconds) AS min_duration_seconds,
    MAX(duration_seconds) AS max_duration_seconds
FROM videos;
```

Після виконання запиту PostgreSQL повертає один рядок з узагальненими статистичними показниками для таблиці `videos`.

---

## 2. GROUP BY

Другий запит групує відео за значенням поля `visibility`. Для кожної групи визначається кількість відео та їх середня тривалість.

```sql
SELECT
    visibility,
    COUNT(*) AS video_count,
    ROUND(AVG(duration_seconds), 2) AS avg_duration_seconds
FROM videos
GROUP BY visibility
ORDER BY video_count DESC, visibility;
```

Конструкція `GROUP BY` об'єднує записи з однаковим значенням `visibility`, після чого агрегатні функції застосовуються окремо до кожної групи.

---

## 3. GROUP BY + HAVING

У цьому запиті визначається кількість відео кожного автора та їх сумарна тривалість. Умова `HAVING COUNT(v.video_id) >= 1` залишає лише тих користувачів, які мають хоча б одне відео.

```sql
SELECT
    u.user_id,
    u.username,
    COUNT(v.video_id) AS video_count,
    COALESCE(SUM(v.duration_seconds), 0) AS total_duration_seconds
FROM users u
JOIN videos v ON v.user_id = u.user_id
GROUP BY u.user_id, u.username
HAVING COUNT(v.video_id) >= 1
ORDER BY video_count DESC, u.username;
```

На відміну від `WHERE`, оператор `HAVING` застосовується вже після групування та дозволяє фільтрувати сформовані групи.

---

## 4. INNER JOIN

Запит об'єднує таблиці `videos` та `users`. У результаті для кожного відео виводиться його автор.

```sql
SELECT
    v.video_id,
    v.title,
    v.visibility,
    u.username AS author
FROM videos v
INNER JOIN users u ON u.user_id = v.user_id
ORDER BY u.username, v.title;
```

`INNER JOIN` повертає лише ті записи, для яких існує відповідність у двох таблицях.

---

## 5. LEFT JOIN

Наступний запит виводить усіх користувачів та кількість створених ними відео.

```sql
SELECT
    u.user_id,
    u.username,
    COUNT(v.video_id) AS video_count
FROM users u
LEFT JOIN videos v ON v.user_id = u.user_id
GROUP BY u.user_id, u.username
ORDER BY video_count DESC, u.username;
```

Використання `LEFT JOIN` важливе тим, що в результаті залишаються навіть користувачі, які не мають жодного відео. Для таких користувачів `COUNT(v.video_id)` повертає `0`.

---

## 6. FULL OUTER JOIN

У цьому запиті таблиця користувачів об'єднується з таблицею підписок.

```sql
SELECT
    u.username,
    s.subscription_id,
    s.channel_id
FROM users u
FULL OUTER JOIN subscriptions s
    ON u.user_id = s.subscriber_id
ORDER BY u.username NULLS LAST, s.subscription_id;
```

`FULL OUTER JOIN` повертає всі рядки з обох таблиць. Якщо для запису немає відповідності в іншій таблиці, відповідні поля мають значення `NULL`.

---

## 7. CROSS JOIN

Запит формує всі можливі комбінації користувачів та наявних типів видимості відео.

```sql
SELECT
    u.username,
    vis.visibility
FROM users u
CROSS JOIN (
    SELECT DISTINCT visibility
    FROM videos
) AS vis
ORDER BY u.username, vis.visibility;
```

`CROSS JOIN` створює декартовий добуток двох наборів даних. Кожен користувач поєднується з кожним значенням `visibility`.

---

## 8. Підзапит: відео довші за середнє

Підзапит обчислює середню тривалість усіх відео. Основний запит після цього відбирає лише ті відео, тривалість яких перевищує середнє значення.

```sql
SELECT
    video_id,
    title,
    duration_seconds
FROM videos
WHERE duration_seconds > (
    SELECT AVG(duration_seconds)
    FROM videos
)
ORDER BY duration_seconds DESC;
```

Спочатку виконується внутрішній запит `SELECT AVG(duration_seconds)`, а його результат використовується як умова у зовнішньому запиті.

---

## 9. Підзапит: користувачі, які мають підписки

Останній запит використовує оператор `IN` та підзапит до таблиці `subscriptions`.

```sql
SELECT
    user_id,
    username,
    email
FROM users
WHERE user_id IN (
    SELECT subscriber_id
    FROM subscriptions
)
ORDER BY username;
```

Підзапит повертає ідентифікатори користувачів, які є підписниками хоча б одного каналу. Зовнішній запит отримує повну інформацію про цих користувачів з таблиці `users`.

---

## Скріншоти виконання

### 1. Агрегатні функції

<img src="screenshots/01_aggregate_functions.png" style="width: 100%; max-width: 800px;">

### 2. GROUP BY

<img src="screenshots/02_group_by.png" style="width: 100%; max-width: 800px;">

### 3. GROUP BY + HAVING

<img src="screenshots/03_group_by_having.png" style="width: 100%; max-width: 800px;">

### 4. INNER JOIN

<img src="screenshots/04_inner_join.png" style="width: 100%; max-width: 800px;">

### 5. LEFT JOIN

<img src="screenshots/05_left_join.png" style="width: 100%; max-width: 800px;">

### 6. FULL OUTER JOIN

<img src="screenshots/06_full_outer_join.png" style="width: 100%; max-width: 800px;">

### 7. CROSS JOIN

<img src="screenshots/07_cross_join.png" style="width: 100%; max-width: 800px;">

### 8. Підзапит із AVG

<img src="screenshots/08_subquery_avg.png" style="width: 100%; max-width: 800px;">

### 9. Підзапит із IN

<img src="screenshots/09_subquery_subscriptions.png" style="width: 100%; max-width: 800px;">

---

## Висновок

У лабораторній роботі було виконано аналітичні SQL-запити до бази даних VideoHub. Було використано агрегатні функції `COUNT`, `SUM`, `AVG`, `MIN` і `MAX`, конструкції `GROUP BY` та `HAVING`, а також типи об'єднання `INNER JOIN`, `LEFT JOIN`, `FULL OUTER JOIN` і `CROSS JOIN`.

Окремо було розглянуто використання підзапитів для порівняння значення з агрегованим результатом та для відбору користувачів за даними з іншої таблиці. Виконання лабораторної роботи показало, як SQL може використовуватись для отримання узагальненої та аналітичної інформації з реляційної бази даних.
