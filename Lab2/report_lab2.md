<div style="text-align: center; font-size: 22px; margin-top: 60px;">

Міністерство освіти і науки України

Національний технічний університет України

«Київський політехнічний інститут імені Ігоря Сікорського»

Факультет інформатики та обчислювальної техніки

Кафедра обчислювальної техніки

</div>

<div style="text-align: center; margin-top: 120px;">

<h1 style="font-size: 30px;">Лабораторна робота №2</h1>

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

**Тема:** перетворення концептуальної ER-моделі VideoHub у фізичну схему PostgreSQL.

Мета роботи - реалізувати п'ять сутностей з Lab 1 як таблиці PostgreSQL, визначити первинні й зовнішні ключі, застосувати обмеження цілісності та додати тестові дані.

---

## Короткий опис схеми

Схема містить таблиці `users`, `videos`, `comments`, `video_likes` та `subscriptions`. Зв'язок User→Video реалізовано зовнішнім ключем `videos.user_id`. Коментар містить два зовнішні ключі: автора і відео. `video_likes` є асоціативною таблицею між користувачем та відео. `subscriptions` реалізує рекурсивний зв'язок User↔User через ролі підписника та каналу.

---

## SQL DDL та тестові дані

Повний виконуваний код знаходиться у файлі `queries.sql`. Скрипт починається з `CREATE EXTENSION IF NOT EXISTS pgcrypto`, очищає попередні таблиці у безпечному порядку, створює нові таблиці, вставляє дані й завершується перевірочними `SELECT *`.

```sql
-- Lab 2 - VideoHub PostgreSQL schema and seed data
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DROP TABLE IF EXISTS subscriptions CASCADE;
DROP TABLE IF EXISTS video_likes CASCADE;
DROP TABLE IF EXISTS comments CASCADE;
DROP TABLE IF EXISTS videos CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT,
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE videos (
    video_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    video_url TEXT NOT NULL UNIQUE,
    thumbnail_url TEXT,
    duration_seconds INTEGER NOT NULL CHECK (duration_seconds > 0),
    visibility VARCHAR(10) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'unlisted', 'private')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE comments (
    comment_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    video_id UUID NOT NULL REFERENCES videos(video_id) ON DELETE CASCADE,
    content TEXT NOT NULL CHECK (char_length(btrim(content)) > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ,
    CHECK (updated_at IS NULL OR updated_at >= created_at)
);

CREATE TABLE video_likes (
    like_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    video_id UUID NOT NULL REFERENCES videos(video_id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_video_like UNIQUE (user_id, video_id)
);

CREATE TABLE subscriptions (
    subscription_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscriber_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    channel_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_subscription UNIQUE (subscriber_id, channel_id),
    CONSTRAINT chk_no_self_subscription CHECK (subscriber_id <> channel_id)
);

INSERT INTO users (user_id, username, email, password_hash, avatar_url) VALUES
('00000000-0000-0000-0000-000000000001','oleksandr','oleksandr.chakun@example.com','hash_oleksandr','https://videohub.local/a/oleksandr.png'),
('00000000-0000-0000-0000-000000000002','anna','anna@example.com','hash_anna','https://videohub.local/a/anna.png'),
('00000000-0000-0000-0000-000000000003','bohdan','bohdan@example.com','hash_bohdan',NULL),
('00000000-0000-0000-0000-000000000004','iryna','iryna@example.com','hash_iryna','https://videohub.local/a/iryna.png'),
('00000000-0000-0000-0000-000000000005','maksym','maksym@example.com','hash_maksym',NULL);

INSERT INTO videos (video_id,user_id,title,description,video_url,thumbnail_url,duration_seconds,visibility) VALUES
('10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000001','C# Basics','Основи C# для початківців','https://videohub.local/v/csharp-basics.mp4','https://videohub.local/t/csharp-basics.jpg',600,'public'),
('10000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000001','PostgreSQL Intro','Вступ до PostgreSQL','https://videohub.local/v/postgresql-intro.mp4','https://videohub.local/t/postgresql-intro.jpg',720,'public'),
('10000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000002','ER Diagrams','Проєктування ER-діаграм','https://videohub.local/v/er-diagrams.mp4','https://videohub.local/t/er-diagrams.jpg',480,'public'),
('10000000-0000-0000-0000-000000000004','00000000-0000-0000-0000-000000000003','Git Workflow','Базовий Git workflow','https://videohub.local/v/git-workflow.mp4','https://videohub.local/t/git-workflow.jpg',300,'unlisted'),
('10000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000002','SQL JOINs','INNER, LEFT та інші JOIN','https://videohub.local/v/sql-joins.mp4','https://videohub.local/t/sql-joins.jpg',540,'public'),
('10000000-0000-0000-0000-000000000006','00000000-0000-0000-0000-000000000004','Prisma Migrations','Міграції Prisma ORM','https://videohub.local/v/prisma-migrations.mp4','https://videohub.local/t/prisma-migrations.jpg',420,'private');

INSERT INTO comments (comment_id,user_id,video_id,content) VALUES
('20000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001','Корисне пояснення C#!'),
('20000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001','Дякую за приклад.'),
('20000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000003','Гарна діаграма.'),
('20000000-0000-0000-0000-000000000004','00000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000002','PostgreSQL тепер зрозуміліший.'),
('20000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000005','JOIN приклади дуже корисні.'),
('20000000-0000-0000-0000-000000000006','00000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000005','Чекаю продовження.'),
('20000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000006','Цікаво про Prisma.'),
('20000000-0000-0000-0000-000000000008','00000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000002','Дякую!');

INSERT INTO video_likes (like_id,user_id,video_id) VALUES
('30000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001'),
('30000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001'),
('30000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001'),
('30000000-0000-0000-0000-000000000004','00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000003'),
('30000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000003'),
('30000000-0000-0000-0000-000000000006','00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000005'),
('30000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000005'),
('30000000-0000-0000-0000-000000000008','00000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000005'),
('30000000-0000-0000-0000-000000000009','00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002'),
('30000000-0000-0000-0000-000000000010','00000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000002'),
('30000000-0000-0000-0000-000000000011','00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000006'),
('30000000-0000-0000-0000-000000000012','00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000004');

INSERT INTO subscriptions (subscription_id,subscriber_id,channel_id) VALUES
('40000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000001'),
('40000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000001'),
('40000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000004','00000000-0000-0000-0000-000000000001'),
('40000000-0000-0000-0000-000000000004','00000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000002'),
('40000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000002'),
('40000000-0000-0000-0000-000000000006','00000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000002'),
('40000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000001');

SELECT * FROM users ORDER BY username;
SELECT * FROM videos ORDER BY title;
SELECT * FROM comments ORDER BY created_at, comment_id;
SELECT * FROM video_likes ORDER BY like_id;
SELECT * FROM subscriptions ORDER BY subscription_id;

```

---

## Таблиця users

`user_id` - UUID і первинний ключ. `username` та `email` є обов'язковими й унікальними. `password_hash` допускає NULL, оскільки користувач теоретично може авторизуватися зовнішнім провайдером. `avatar_url` є необов'язковим. `created_at` автоматично отримує поточний час.

## Таблиця videos

`video_id` - первинний ключ. `user_id` посилається на `users(user_id)` та використовує `ON DELETE CASCADE`, тому при видаленні автора його відео не залишаються без власника. `duration_seconds` перевіряється через `CHECK (> 0)`. `visibility` обмежено трьома значеннями: public, unlisted і private. URL відео є унікальним.

## Таблиця comments

Коментар має автора й відео через два зовнішні ключі. Порожній текст заборонено через `CHECK (char_length(btrim(content)) > 0)`. Якщо `updated_at` задано, він не може бути раніше за `created_at`.

## Таблиця video_likes

Окрім окремого UUID-ключа, таблиця має обмеження `UNIQUE(user_id, video_id)`. Воно гарантує, що один користувач не створить два лайки для одного відео.

## Таблиця subscriptions

`subscriber_id` та `channel_id` обидва посилаються на `users`. `UNIQUE(subscriber_id, channel_id)` забороняє дублікати, а `CHECK (subscriber_id <> channel_id)` забороняє підписку на самого себе.

---

## Дані для перевірки

Скрипт додає 5 користувачів, 6 відео, 8 коментарів, 12 вподобань і 7 підписок. Така кількість даних достатня не лише для перевірки DDL, але й для наступних лабораторних робіт з OLTP та OLAP.

---

## Схема, що використовується

Нижче наведена ER-схема VideoHub, на якій базуються таблиці та запити цієї лабораторної роботи.

<img src="screenshots/schema_reference.png" style="width: 100%; max-width: 800px;">

---

## Скріншоти виконання

Після реального запуску `queries.sql` у pgAdmin потрібно додати скріншоти, перелічені в `screenshots/README.md`. Підроблені скріншоти у комплект не включені.

---

## Скріншоти виконання

Нижче наведено результати реального виконання SQL-коду в PostgreSQL.

### Створення таблиць

<img src="screenshots/01_create_tables.png" style="width: 100%; max-width: 800px;">

### Додавання тестових даних

<img src="screenshots/02_insert_data.png" style="width: 100%; max-width: 800px;">

### Перевірка таблиці users

<img src="screenshots/03_select_users.png" style="width: 100%; max-width: 800px;">

### Перевірка таблиці videos

<img src="screenshots/04_select_videos.png" style="width: 100%; max-width: 800px;">

### Перевірка таблиці comments

<img src="screenshots/05_select_comments.png" style="width: 100%; max-width: 800px;">

### Перевірка таблиці video_likes

<img src="screenshots/06_select_video_likes.png" style="width: 100%; max-width: 800px;">

### Перевірка таблиці subscriptions

<img src="screenshots/07_select_subscriptions.png" style="width: 100%; max-width: 800px;">

---

## Висновок

ER-модель VideoHub перетворено на реляційну схему PostgreSQL. Для всіх таблиць визначено первинні ключі, зовнішні ключі та змістовні обмеження `NOT NULL`, `UNIQUE`, `CHECK` і `DEFAULT`. Тестові дані узгоджені зі зв'язками та можуть використовуватися в Lab 3-4.
