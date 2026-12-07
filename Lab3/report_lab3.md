<div style="text-align: center; font-size: 22px; margin-top: 60px;">

Міністерство освіти і науки України

Національний технічний університет України

«Київський політехнічний інститут імені Ігоря Сікорського»

Факультет інформатики та обчислювальної техніки

Кафедра обчислювальної техніки

</div>

<div style="text-align: center; margin-top: 120px;">

<h1 style="font-size: 30px;">Лабораторна робота №3</h1>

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

## Тема та мета

**Тема:** OLTP-операції маніпулювання даними в PostgreSQL.

Мета - виконати короткі транзакційні операції `SELECT`, `INSERT`, `UPDATE` та `DELETE` над базою VideoHub, використовуючи безпечні умови `WHERE` і перевірку стану до та після змін.

---

## Підготовка

Перед виконанням Lab 3 рекомендовано повторно запустити `Lab2/queries.sql`, щоб початкові дані були однаковими. Файл `queries.sql` Lab 3 спеціально використовує окремі UUID для тестових записів і на початку очищає саме ці записи, тому його можна виконувати повторно.

---

## SQL-запити

```sql
-- Lab 3 - VideoHub OLTP / DML
-- Перед запуском рекомендовано виконати Lab2/queries.sql для однакового початкового стану.

-- SELECT 1: публічні відео довші за 8 хвилин
SELECT video_id, title, duration_seconds
FROM videos
WHERE visibility = 'public' AND duration_seconds > 480
ORDER BY duration_seconds DESC;

-- SELECT 2: пошук користувачів за доменом email
SELECT user_id, username, email
FROM users
WHERE email LIKE '%@example.com'
ORDER BY username;

-- SELECT 3: відео, в назві яких є SQL
SELECT video_id, title, visibility
FROM videos
WHERE title ILIKE '%sql%'
ORDER BY title;

-- SELECT 4: коментарі до конкретного відео
SELECT comment_id, user_id, content
FROM comments
WHERE video_id = '10000000-0000-0000-0000-000000000005'
ORDER BY created_at;

-- SELECT 5: підписки на канал oleksandr
SELECT subscription_id, subscriber_id, channel_id
FROM subscriptions
WHERE channel_id = '00000000-0000-0000-0000-000000000001'
ORDER BY created_at;

-- Прибирання тестових записів, щоб скрипт можна було запускати повторно
DELETE FROM comments WHERE comment_id = '21000000-0000-0000-0000-000000000001';
DELETE FROM videos WHERE video_id = '11000000-0000-0000-0000-000000000001';
DELETE FROM users WHERE user_id = '01000000-0000-0000-0000-000000000001';

-- INSERT: стан до
SELECT * FROM users
WHERE user_id = '01000000-0000-0000-0000-000000000001';

INSERT INTO users (user_id, username, email, password_hash)
VALUES ('01000000-0000-0000-0000-000000000001','demo_user','demo.user@example.com','hash_demo');

-- INSERT: стан після
SELECT * FROM users
WHERE user_id = '01000000-0000-0000-0000-000000000001';

INSERT INTO videos (video_id,user_id,title,description,video_url,duration_seconds,visibility)
VALUES ('11000000-0000-0000-0000-000000000001',
        '01000000-0000-0000-0000-000000000001',
        'Draft SQL Video','Тестовий запис для OLTP',
        'https://videohub.local/v/demo-sql.mp4',240,'private');

-- UPDATE: до зміни
SELECT video_id, title, visibility
FROM videos
WHERE video_id = '11000000-0000-0000-0000-000000000001';

UPDATE videos
SET title = 'SQL Transactions Demo', visibility = 'unlisted'
WHERE video_id = '11000000-0000-0000-0000-000000000001';

-- UPDATE: після зміни
SELECT video_id, title, visibility
FROM videos
WHERE video_id = '11000000-0000-0000-0000-000000000001';

-- DELETE: створюємо коментар, перевіряємо, видаляємо та перевіряємо ще раз
INSERT INTO comments (comment_id,user_id,video_id,content)
VALUES ('21000000-0000-0000-0000-000000000001',
        '01000000-0000-0000-0000-000000000001',
        '11000000-0000-0000-0000-000000000001',
        'Тимчасовий коментар для перевірки DELETE');

SELECT * FROM comments
WHERE comment_id = '21000000-0000-0000-0000-000000000001';

DELETE FROM comments
WHERE comment_id = '21000000-0000-0000-0000-000000000001';

SELECT * FROM comments
WHERE comment_id = '21000000-0000-0000-0000-000000000001';

```

---

## SELECT

Перші п'ять запитів показують різні способи отримання даних. Використано фільтрацію за `visibility`, порівняння числового поля `duration_seconds`, пошук через `LIKE`/`ILIKE`, фільтр за UUID і сортування `ORDER BY`. Виводяться лише потрібні стовпці, а не `SELECT *`, коли повний рядок не потрібен.

## INSERT

Перед вставкою `demo_user` виконується `SELECT` за його фіксованим UUID. Після `INSERT` той самий `SELECT` підтверджує появу запису. Далі додається тестове відео, пов'язане з новим користувачем через зовнішній ключ.

## UPDATE

Перед зміною виводяться `title` і `visibility`. `UPDATE` змінює лише один рядок, оскільки умова `WHERE` використовує конкретний `video_id`. Після зміни повторний `SELECT` показує нову назву та режим доступу.

## DELETE

Для безпечної демонстрації створюється окремий тестовий коментар. Спочатку `SELECT` підтверджує його існування, потім `DELETE ... WHERE comment_id = ...` видаляє лише цей рядок, а фінальний `SELECT` має повернути 0 рядків.

---

## Безпека операцій

Критично важливо не запускати `UPDATE` або `DELETE` без `WHERE`, якщо метою не є зміна всієї таблиці. У цій роботі всі операції зміни використовують конкретні ідентифікатори, тому вони не впливають на інші дані VideoHub.

---

## Схема, що використовується

Нижче наведена ER-схема VideoHub, на якій базуються таблиці та запити цієї лабораторної роботи.

<img src="screenshots/schema_reference.png" style="width: 100%; max-width: 800px;">

---

## Скріншоти виконання

Нижче наведено результати реального виконання OLTP-запитів у PostgreSQL.

### SELECT 1 — публічні відео тривалістю понад 480 секунд

<img src="screenshots/01_select_public_videos.png" style="width: 100%; max-width: 800px;">

### SELECT 2 — користувачі з доменом example.com

<img src="screenshots/02_select_users_email.png" style="width: 100%; max-width: 800px;">

### SELECT 3 — відео з SQL у назві

<img src="screenshots/03_select_sql_videos.png" style="width: 100%; max-width: 800px;">

### SELECT 4 — коментарі до вибраного відео

<img src="screenshots/04_select_comments.png" style="width: 100%; max-width: 800px;">

### SELECT 5 — підписки на канал

<img src="screenshots/05_select_subscriptions.png" style="width: 100%; max-width: 800px;">

### INSERT — стан до додавання користувача

<img src="screenshots/06_insert_before.png" style="width: 100%; max-width: 800px;">

### INSERT — стан після додавання користувача

<img src="screenshots/07_insert_after.png" style="width: 100%; max-width: 800px;">

### UPDATE — стан до зміни відео

<img src="screenshots/08_update_before.png" style="width: 100%; max-width: 800px;">

### UPDATE — стан після зміни відео

<img src="screenshots/09_update_after.png" style="width: 100%; max-width: 800px;">

### DELETE — стан до видалення коментаря

<img src="screenshots/10_delete_before.png" style="width: 100%; max-width: 800px;">

### DELETE — стан після видалення коментаря

<img src="screenshots/11_delete_after.png" style="width: 100%; max-width: 800px;">
---

## Висновок

У Lab 3 перевірено базові OLTP-операції PostgreSQL. Запити вибирають окремі записи, додають нові дані, змінюють конкретний рядок і безпечно видаляють тестовий запис. Умови `WHERE` та перевірочні `SELECT` дозволяють контролювати вплив кожної операції.
