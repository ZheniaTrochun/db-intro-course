-- ============================================
-- Lab 5: Нормалізація — аналіз 1NF/2NF/3NF
-- Проєкт: VideoHub (відеохостинг-платформа)
-- Степаненко Денис, ІМ-051
-- ============================================

-- ============================================
-- АНАЛІЗ ПОТОЧНОЇ СХЕМИ
-- ============================================

-- 1. Структура всіх таблиць: колонки та типи
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('User', 'Video', 'Comment', 'Like', 'Subscription')
ORDER BY table_name, ordinal_position;

-- 2. Усі обмеження схеми (PK, FK, CHECK, UNIQUE)
SELECT conrelid::regclass AS table_name, conname, contype, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
ORDER BY conrelid::regclass::text, contype;

-- ============================================
-- ПЕРЕВІРКА 1NF — АТОМАРНІСТЬ
-- ============================================

-- 1NF: кожна комірка містить одне атомарне значення.
-- У схемі VideoHub немає списків у комірках: теги, телефони,
-- ролі зберігаються окремими таблицями/рядками, не через кому.
-- Перевірка: жодна колонка не є масивом.
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND data_type = 'ARRAY'
  AND table_name IN ('User', 'Video', 'Comment', 'Like', 'Subscription');
-- Очікуємо: 0 рядків — порушень 1NF немає.

-- ============================================
-- ПЕРЕВІРКА 2NF — ЧАСТКОВІ ЗАЛЕЖНОСТІ
-- ============================================

-- 2NF стосується таблиць із композитним ключем: Like(user_id, video_id)
-- та Subscription(subscriber_id, channel_id).
-- Не-ключовий атрибут цих таблиць — created_at — залежить від ПАРИ
-- (факт лайка існує саме для пари юзер+відео), а не від частини ключа.
-- Часткових залежностей немає → 2NF виконано.

-- Демонстрація: created_at має сенс лише для повної пари
SELECT user_id, video_id, created_at FROM "Like" LIMIT 3;

-- ============================================
-- ПЕРЕВІРКА 3NF — ТРАНЗИТИВНІ ЗАЛЕЖНОСТІ
-- ============================================

-- 3NF: не-ключовий атрибут не залежить від іншого не-ключового.
-- У "Video" немає author_email/author_name — тільки author_id (FK).
-- Email живе в "User" і змінюється в ОДНОМУ місці.
-- Перевірка: у Video немає колонок, що дублюють атрибути User.
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'Video'
  AND column_name LIKE 'author_%';
-- Очікуємо: лише author_id.

-- Висновок аналізу: робоча схема вже у 3NF за дизайном.
-- Тому порушення створюємо навмисно — однією таблицею, яка потім
-- проходить УВЕСЬ конвейєр нормалізації: UNF → 1NF → 2NF → 3NF.

-- ============================================
-- UNF — НЕНОРМАЛІЗОВАНИЙ СТАН
-- Одна таблиця з трьома діагнозами:
--   1) tags списком через кому (повторювана група) — не 1NF
--   2) category_and_subcategory 'A/B' (два факти в комірці) — не 1NF
--   3) author_username + author_email транзитивно через author_id — не 3NF
-- Обмежень (FK/CHECK) немає — частина «хвороби».
-- ============================================

CREATE TABLE "VideoDenormalized" (
    id                       UUID PRIMARY KEY,
    title                    VARCHAR(255) NOT NULL,
    url                      VARCHAR(500) NOT NULL,
    views                    INTEGER NOT NULL DEFAULT 0,
    author_id                UUID,
    author_username          VARCHAR(100) NOT NULL,
    author_email             VARCHAR(255) NOT NULL,
    tags                     TEXT NOT NULL,
    category_and_subcategory VARCHAR(100) NOT NULL
);

INSERT INTO "VideoDenormalized"
    (id, title, url, views, author_id, author_username, author_email, tags, category_and_subcategory)
VALUES
    ('b2c3d4e5-0001-0000-0000-000000000001', 'PostgreSQL Tutorial for Beginners',
     'https://cdn.videohub.com/videos/vid1.mp4', 15420,
     'a1b2c3d4-0001-0000-0000-000000000001', 'denys_dev', 'denys@example.com',
     'postgresql,database,tutorial,beginners', 'Tech/Databases'),
    ('b2c3d4e5-0002-0000-0000-000000000002', 'Elden Ring — Final Boss Fight',
     'https://cdn.videohub.com/videos/vid2.mp4', 89300,
     'a1b2c3d4-0002-0000-0000-000000000002', 'maria_gaming', 'maria@example.com',
     'gaming,eldenring,rpg,bossfight', 'Gaming/RPG'),
    ('b2c3d4e5-0003-0000-0000-000000000003', 'How to Make Perfect Pasta Carbonara',
     'https://cdn.videohub.com/videos/vid3.mp4', 5230,
     'a1b2c3d4-0003-0000-0000-000000000003', 'oleg_cook', 'oleg@example.com',
     'cooking,pasta,italian,recipe', 'Cooking/Italian'),
    ('b2c3d4e5-0004-0000-0000-000000000004', 'Exploring Tokyo — Shibuya at Night',
     'https://cdn.videohub.com/videos/vid4.mp4', 32100,
     'a1b2c3d4-0004-0000-0000-000000000004', 'anna_travel', 'anna@example.com',
     'travel,tokyo,japan,nightwalk', 'Travel/Japan'),
    ('b2c3d4e5-0005-0000-0000-000000000005', 'Acoustic Guitar Cover — Wonderwall',
     'https://cdn.videohub.com/videos/vid5.mp4', 12750,
     'a1b2c3d4-0005-0000-0000-000000000005', 'max_music', 'max@example.com',
     'music,guitar,cover', 'Music/Cover');

SELECT * FROM "VideoDenormalized";

-- Мінімальний набір ФЗ початкової таблиці (мінімальне покриття):
--   id        → title, url, views, author_id, tags, category_and_subcategory
--   author_id → author_username, author_email
-- author_username/email НЕ входять у залежність від id, бо виводяться
-- транзитивно: id → author_id → author_username, author_email.

-- ============================================
-- ДІАГНОСТИКА — ЗАПИТИ-ДІАГНОЗИ (до лікування)
-- ============================================

-- Діагноз 1: пошук по списку тегів — LIKE-хак.
-- Підрядковий збіг знайде і 'database' всередині 'databases';
-- індексу немає; порядок тегів у списку ламає точне порівняння.
SELECT title, tags FROM "VideoDenormalized"
WHERE tags LIKE '%database%';

-- Діагноз 2: дублі довідника автора — email повторюється
-- у кожному відео автора. Зміна email = оновити всі рядки,
-- пропустити один = розсинхрон (аномалія оновлення).
SELECT author_username, author_email, COUNT(*) AS videos
FROM "VideoDenormalized"
GROUP BY author_username, author_email;

-- Діагноз 3: два факти в одній комірці — запит «усі відео
-- категорії Tech» змушений різати рядок:
SELECT title, split_part(category_and_subcategory, '/', 1) AS category
FROM "VideoDenormalized"
WHERE split_part(category_and_subcategory, '/', 1) = 'Tech';

-- ============================================
-- ПЕРЕХІД ДО 1NF — АТОМАРНІСТЬ
-- Два кроки: (a) розділити складений атрибут на місці через ALTER,
-- (b) повторювану групу тегів розгорнути в окремі рядки.
-- ============================================

-- Крок 1NF-a: ALTER-хірургія на живій таблиці.
-- Золоте правило міграції: спочатку ADD нового, потім
-- перенесення даних, і лише потім DROP старого.

ALTER TABLE "VideoDenormalized" ADD COLUMN category    VARCHAR(50);
ALTER TABLE "VideoDenormalized" ADD COLUMN subcategory VARCHAR(50);

UPDATE "VideoDenormalized"
SET category    = split_part(category_and_subcategory, '/', 1),
    subcategory = split_part(category_and_subcategory, '/', 2);

-- Перевірка перенесення: старе і нове поруч
SELECT title, category_and_subcategory, category, subcategory
FROM "VideoDenormalized";

ALTER TABLE "VideoDenormalized" DROP COLUMN category_and_subcategory;

-- Крок 1NF-b: повторювана група tags розгортається в рядки.
-- Класичне правило 1NF: один рядок на одне значення групи,
-- тому ключ стає складеним (video_id, tag_name), а атрибути
-- відео повторюються у кожному рядку своєї групи.
CREATE TABLE "VideoFlat" AS
SELECT
    id              AS video_id,
    trim(unnest(string_to_array(tags, ','))) AS tag_name,
    title, url, views,
    author_id, author_username, author_email,
    category, subcategory
FROM "VideoDenormalized";

ALTER TABLE "VideoFlat" ADD PRIMARY KEY (video_id, tag_name);

-- Таблиця UNF-стану більше не потрібна: весь її вміст
-- переупакований у VideoFlat.
DROP TABLE "VideoDenormalized";

-- Стан 1NF: 19 рядків — по одному на пару (відео, тег).
SELECT * FROM "VideoFlat" ORDER BY video_id, tag_name;

-- ФЗ стану 1NF (мінімальне покриття):
--   (video_id, tag_name) → title, url, views, author_id, category, subcategory
--   video_id  → title, url, views, author_id, category, subcategory  ← ЧАСТКОВА!
--   author_id → author_username, author_email                        ← транзитивна
-- Неключові атрибути залежать від ЧАСТИНИ ключа video_id — це
-- порушення 2NF, і воно видно наживо:

-- Діагноз 2NF: title/url повторюються в кожному рядку того самого
-- відео. Перейменування відео = оновлення кількох рядків.
SELECT video_id, title, COUNT(*) AS duplicated_rows
FROM "VideoFlat"
GROUP BY video_id, title
HAVING COUNT(*) > 1;

-- ============================================
-- ПЕРЕХІД ДО 2NF — УСУНЕННЯ ЧАСТКОВИХ ЗАЛЕЖНОСТЕЙ
-- Декомпозиція без втрат за детермінантом часткової залежності:
--   VideoMain    — усе, що залежить лише від video_id
--   VideoTagLink — чиста пара складеного ключа
-- ============================================

CREATE TABLE "VideoMain" AS
SELECT DISTINCT video_id, title, url, views,
       author_id, author_username, author_email, category, subcategory
FROM "VideoFlat";

ALTER TABLE "VideoMain" ADD PRIMARY KEY (video_id);

CREATE TABLE "VideoTagLink" AS
SELECT video_id, tag_name
FROM "VideoFlat";

ALTER TABLE "VideoTagLink" ADD PRIMARY KEY (video_id, tag_name);

-- Стан 2NF: 5 рядків відео + 19 зв'язків.
SELECT * FROM "VideoMain" ORDER BY video_id;
SELECT * FROM "VideoTagLink" ORDER BY video_id, tag_name;

-- ДОВЕДЕННЯ ДЕКОМПОЗИЦІЇ БЕЗ ВТРАТ:
-- JOIN двох проєкцій відтворює VideoFlat точно — обидва EXCEPT = 0 рядків.
SELECT 'flat_minus_reconstructed' AS check_direction, COUNT(*) AS rows_diff
FROM (
    SELECT video_id, tag_name, title, url, views, author_id, category, subcategory
    FROM "VideoFlat"
    EXCEPT
    SELECT l.video_id, l.tag_name, m.title, m.url, m.views, m.author_id, m.category, m.subcategory
    FROM "VideoMain" m
    JOIN "VideoTagLink" l ON l.video_id = m.video_id
) x
UNION ALL
SELECT 'reconstructed_minus_flat', COUNT(*)
FROM (
    SELECT l.video_id, l.tag_name, m.title, m.url, m.views, m.author_id, m.category, m.subcategory
    FROM "VideoMain" m
    JOIN "VideoTagLink" l ON l.video_id = m.video_id
    EXCEPT
    SELECT video_id, tag_name, title, url, views, author_id, category, subcategory
    FROM "VideoFlat"
) y;
-- Очікуємо: 0 і 0 — жоден факт не втрачено і не вигадано.

-- VideoFlat зіграв свою роль — стан 1NF задокументовано,
-- робочі таблиці стану 2NF лишаються.
DROP TABLE "VideoFlat";

-- ФЗ стану 2NF:
--   VideoMain:    video_id → title, url, views, author_id, category, subcategory
--                 author_id → author_username, author_email  ← транзитивна!
--   VideoTagLink: неключових атрибутів немає — порушень бути не може.
-- Часткові залежності усунені, але в VideoMain лишилася
-- транзитивна: video_id → author_id → username/email — це не 3NF.

-- Діагноз 3NF: email автора дублюється у кожному його відео.
SELECT author_username, author_email, COUNT(*) AS videos
FROM "VideoMain"
GROUP BY author_username, author_email;

-- ============================================
-- ПЕРЕХІД ДО 3NF — УСУНЕННЯ ТРАНЗИТИВНИХ ЗАЛЕЖНОСТЕЙ
-- Декомпозиція за детермінантом author_id:
--   Author     — атрибути автора живуть один раз
--   VideoFinal — відео знає лише author_id (FK)
-- ============================================

CREATE TABLE "Author" AS
SELECT DISTINCT author_id, author_username AS username, author_email AS email
FROM "VideoMain";

ALTER TABLE "Author" ADD PRIMARY KEY (author_id);

CREATE TABLE "VideoFinal" AS
SELECT video_id, title, url, views, category, subcategory, author_id
FROM "VideoMain";

ALTER TABLE "VideoFinal" ADD PRIMARY KEY (video_id);
ALTER TABLE "VideoFinal"
    ADD CONSTRAINT fk_video_author FOREIGN KEY (author_id)
    REFERENCES "Author"(author_id);

DROP TABLE "VideoMain";

-- Стан 3NF: три таблиці, у кожній неключові атрибути залежать
-- лише від ключа свого відношення.
SELECT * FROM "Author" ORDER BY author_id;
SELECT * FROM "VideoFinal" ORDER BY video_id;

-- Верифікація 3NF: email автора тепер у одному місці,
-- JOIN повертає актуальне значення для кожного відео.
SELECT v.title, a.username, a.email
FROM "VideoFinal" v
JOIN "Author" a ON a.author_id = v.author_id
ORDER BY v.title;

-- Контроль повноти: кількість тегів на відео збереглася (4,4,4,4,3 = 19).
SELECT video_id, COUNT(*) AS tags_per_video
FROM "VideoTagLink"
GROUP BY video_id
ORDER BY video_id;

-- Припущення моделі: category і subcategory — незалежні атрибути відео
-- (підкатегорія не визначає категорію), тому разом у VideoFinal вони
-- не створюють транзитивної залежності.

-- ============================================
-- ПЕРЕНЕСЕННЯ РЕЗУЛЬТАТІВ У РОБОЧУ СХЕМУ
-- Конвейєр доведено на копії даних — тепер робоча схема
-- отримує реальні зміни: Video набуває атомарних category/
-- subcategory, а теги моделюються довідником Tag + junction VideoTag.
-- ============================================

-- 1. Video отримує атомарні категорію/підкатегорію (ALTER хворого
--    місця вже не існує — робоча таблиця змінюється напряму).
ALTER TABLE "Video" ADD COLUMN IF NOT EXISTS category    VARCHAR(50);
ALTER TABLE "Video" ADD COLUMN IF NOT EXISTS subcategory VARCHAR(50);

-- 2. Наповнення з результату конвейєра (ті самі video_id).
UPDATE "Video" v
SET category = vf.category, subcategory = vf.subcategory
FROM "VideoFinal" vf
WHERE v.id = vf.video_id;

SELECT id, title, category, subcategory FROM "Video" ORDER BY id;

-- 3. Довідник тегів і junction — легітимне розширення схеми.
CREATE TABLE IF NOT EXISTS "Tag" (
    id   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS "VideoTag" (
    video_id UUID NOT NULL REFERENCES "Video"(id) ON DELETE CASCADE,
    tag_id   UUID NOT NULL REFERENCES "Tag"(id) ON DELETE CASCADE,
    PRIMARY KEY (video_id, tag_id)
);

INSERT INTO "Tag" (name) VALUES
    ('postgresql'), ('database'), ('tutorial'), ('beginners'),
    ('gaming'), ('eldenring'), ('rpg'), ('bossfight'),
    ('cooking'), ('pasta'), ('italian'), ('recipe'),
    ('travel'), ('tokyo'), ('japan'), ('nightwalk'),
    ('music'), ('guitar'), ('cover')
ON CONFLICT (name) DO NOTHING;

-- Зв'язки беруться напряму з результату конвейєра — VideoTagLink
-- вже містить точні пари (video_id, tag_name), перебір не потрібен.
INSERT INTO "VideoTag" (video_id, tag_id)
SELECT l.video_id, t.id
FROM "VideoTagLink" l
JOIN "Tag" t ON t.name = l.tag_name
ON CONFLICT DO NOTHING;

-- Перевірка: рівно 19 зв'язків — стільки ж, скільки у конвейєрі.
SELECT COUNT(*) AS links FROM "VideoTag";

-- ============================================
-- ПРИБИРАННЯ ДЕМОНСТРАЦІЙНИХ ТАБЛИЦЬ
-- Конвейєр завершено, результати перенесені у робочу схему.
-- ============================================

DROP TABLE "VideoFinal";   -- спочатку той, хто має FK
DROP TABLE "Author";
DROP TABLE "VideoTagLink";

-- ============================================
-- ФІНАЛЬНА ВЕРИФІКАЦІЯ РОБОЧОЇ СХЕМИ
-- ============================================

-- 1. Відео з тегами: чесний JOIN замість LIKE-хака — 19 рядків
SELECT v.title, t.name AS tag
FROM "Video" v
INNER JOIN "VideoTag" vt ON v.id = vt.video_id
INNER JOIN "Tag" t ON vt.tag_id = t.id
ORDER BY v.title, t.name;

-- 2. Атомарні категорія/підкатегорія — без розрізання рядків
SELECT title, category, subcategory
FROM "Video"
ORDER BY category, subcategory;

-- 3. Email автора — з першоджерела (User), в одному місці
SELECT v.title, u.username, u.email
FROM "Video" v
JOIN "User" u ON u.id = v.author_id
ORDER BY v.title;

-- 4. Топ тегів — чесний COUNT по junction
SELECT t.name, COUNT(vt.video_id) AS video_count
FROM "Tag" t
LEFT JOIN "VideoTag" vt ON vt.tag_id = t.id
GROUP BY t.name
ORDER BY video_count DESC, t.name;

-- Фінальна схема: User, Video(+category/subcategory), Comment, Like,
-- Subscription, Tag, VideoTag — сім таблиць у 3NF.
-- Канонічний DDL — у normalized_schema.sql.
