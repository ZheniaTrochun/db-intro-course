<div style="text-align: center; font-size: 22px; margin-top: 60px;">

Міністерство освіти і науки України

Національний технічний університет України

«Київський політехнічний інститут імені Ігоря Сікорського»

Факультет інформатики та обчислювальної техніки

Кафедра обчислювальної техніки

</div>

<div style="text-align: center; margin-top: 120px;">

<h1 style="font-size: 30px;">Лабораторна робота №5</h1>

<h2 style="font-size: 24px;">з дисципліни «Бази даних»</h2>

</div>

<div style="text-align: right; margin-top: 120px; font-size: 18px;">

<strong>Виконав:</strong><br>
Степаненко Денис<br>
студент групи ІМ-051<br>
номер у списку групи: 16<br><br>

<strong>Перевірив:</strong><br>
Хмельницький Арсеній Андрійович

</div>

<div style="text-align: center; margin-top: 120px; font-size: 22px;">

Київ 2026

</div>

---

## Короткий виклад вимог

**Завдання:**

Використовуючи схему VideoHub з Lab 2, провести аналіз нормалізації: перевірити схему на відповідність нормальним формам (1NF, 2NF, 3NF), створити денормалізований приклад з навмисними порушеннями, продемонструвати аномалії та виконати нормалізацію — лікування таблиці структурою.

**Чим ця лаба відрізняється від попередніх:**

Лаби 1–4 щось будували: модель (Lab 1), схему (Lab 2), операції (Lab 3), аналітику (Lab 4). Тут — перевірка якості того, що збудоване. Оскільки головна схема нормалізована за дизайном, порушення створюються навмисно — щоб показати, від чого саме захищає нормальна форма.

**Ключові поняття:**

- **Функціональна залежність (A → B)** — значення A однозначно визначає B
- **1NF** — атомарні значення: у комірці одне значення, не список
- **2NF** — неключові атрибути залежать від усього ключа (актуально для складених PK)
- **3NF** — неключовий атрибут не залежить від іншого неключового (без транзитивних залежностей)
- **Аномалії** — наслідки дублювання: оновлення, вставки, видалення

---

## Порядок запуску і перевірки

```bash
psql -U postgres -d videohub -f queries.sql
```

Скрипт виконується повністю згори донизу, порядок критичний: перевірки 1NF/2NF/3NF поточної схеми → створення денормалізованої `VideoDenormalized` → запити-діагнози аномалій → додаткова демонстрація порушення 2NF на складеному ключі → лікування (ALTER-запити + junction-таблиці `Tag`/`VideoTag`) → фінальна верифікація, що дані не втрачені. Очікуваний результат кожного кроку вказаний у коментарях файлу й у відповідних розділах звіту.

Окремо додано `normalized_schema.sql` — канонічний DDL фінальної 3NF-схеми після нормалізації. Він **не запускається разом із queries.sql на робочій базі**, бо перестворює таблиці через `DROP TABLE IF EXISTS`; його призначення — відтворити чисту фінальну структуру на окремій тестовій базі або показати кінцевий результат нормалізації одним файлом.

---

## Аналіз поточної схеми

**Структура та обмеження — база описує сама себе:**

```sql
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('User', 'Video', 'Comment', 'Like', 'Subscription')
ORDER BY table_name, ordinal_position;

SELECT conrelid::regclass AS table_name, conname, contype, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
ORDER BY conrelid::regclass::text, contype;
```

Перший запит повертає карту колонок і типів, другий — карту цілісності: первинні ключі (`p`), зовнішні (`f`), перевірки (`c`), унікальність (`u`). Це матеріал для аналізу: нормальні форми перевіряються по структурі, а не «на око».

**Перевірка 1NF — атомарність:**

```sql
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND data_type = 'ARRAY'
  AND table_name IN ('User', 'Video', 'Comment', 'Like', 'Subscription');
```

Шукаємо колонки-масиви — єдиний тип, який фізично порушує атомарність. Результат: **0 рядків**. Порожній результат тут і є доказом: у схемі немає списків у комірках — теги, телефони, ролі зберігаються окремими рядками пов'язаних таблиць.

**Перевірка 2NF — часткові залежності:**

2NF стосується лише таблиць зі складеним ключем: `Like(user_id, video_id)` та `Subscription(subscriber_id, channel_id)`. Єдиний неключовий атрибут цих таблиць — `created_at` — залежить від **пари**: факт лайка існує саме для пари юзер+відео, не для юзера окремо і не для відео окремо. Часткових залежностей немає — 2NF виконано.

**Перевірка 3NF — транзитивні залежності:**

```sql
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'Video'
  AND column_name LIKE 'author_%';
```

Результат: **тільки `author_id`**. У Video немає `author_email` чи `author_name` — атрибути автора живуть у User, де змінюються в одному місці. Транзитивний ланцюжок `video_id → author_id → email` розірваний на межі таблиць: в межах Video його немає — 3NF виконано.

**Висновок аналізу:** всі 5 таблиць схеми відповідають 3NF за дизайном.

---

## Функціональні залежності початкової схеми

Позначення `A → B` означає: якщо два рядки мають однакове значення `A`, вони зобов'язані мати однакове значення `B`. Нижче — мінімальні нетривіальні залежності, важливі для нормалізації. Тривіальні залежності виду `A → A` не виписуються.

| Таблиця | Ключ / ключі | Функціональні залежності | Наслідок для NF |
|---|---|---|---|
| `User` | первинний `id`; альтернативні унікальні ключі `email`, `username`, `google_id` | `id → email, username, password, google_id, avatar, banner, description, created_at`; `email → id`; `username → id`; `google_id → id` | усі неключові атрибути залежать від ключа, а не один від одного — 3NF |
| `Video` | `id` | `id → title, description, url, thumbnail, views, created_at, author_id` | `author_id` — лише FK, атрибути автора не дублюються; транзитивного ланцюжка всередині таблиці немає — 3NF |
| `Comment` | `id` | `id → text, created_at, user_id, video_id` | весь факт коментаря визначається його ключем — 3NF |
| `Like` | складений `(user_id, video_id)` | `(user_id, video_id) → created_at` | `created_at` залежить від усієї пари, а не від `user_id` чи `video_id` окремо — 2NF виконано |
| `Subscription` | складений `(subscriber_id, channel_id)` | `(subscriber_id, channel_id) → created_at` | аналогічно: залежність від повного складеного ключа, часткової залежності немає — 2NF/3NF |
| `Tag` (після розширення схеми) | первинний `id`; альтернативний унікальний `name` | `id → name`; `name → id` | довідник містить одне значення тега один раз — 3NF |
| `VideoTag` | складений `(video_id, tag_id)` | нетривіальних залежностей неключових атрибутів немає, бо неключових атрибутів немає | часткові й транзитивні залежності неможливі — 3NF |

Залежність `google_id → id` стосується лише не-NULL значень: у SQL кілька рядків можуть мати `NULL` у колонці з UNIQUE, бо `NULL` не порівнюється як звичайне значення. Це не порушує нормалізацію — йдеться про унікальність автентифікатора, коли він існує.

**Найвища нормальна форма початкової схеми:** 3NF. Це не формальне твердження «на око», а наслідок трьох перевірок: значення атомарні (1NF), у композитних ключах `Like`/`Subscription` неключовий `created_at` залежить від повної пари (2NF), а атрибути автора не транзитивно дублюються у `Video` (3NF). Саме тому для демонстрації порушень далі створюється окрема денормалізована таблиця: робоча схема вже нормалізована.

---

## «Хвора» таблиця — денормалізований приклад

Оскільки головна схема чиста, порушення створюються навмисно — три діагнози в одній таблиці:

```sql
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
```

**Три діагнози:**

1. **`tags` списком через кому** — порушення 1NF: у комірці список, а не одне значення
2. **`category_and_subcategory` = 'Tech/Databases'** — порушення 1NF: два факти в одній комірці
3. **`author_username`, `author_email`** — порушення 3NF: транзитивна залежність `id → author_id → username/email` — атрибути автора залежать не від ключа відео, а через автора

**Функціональні залежності «хворої» таблиці:**

```text
id        → title, url, views, author_id, author_username,
            author_email, tags, category_and_subcategory
author_id → author_username, author_email
```

Перша залежність очікувана: `id` — первинний ключ, тому визначає весь рядок. Друга — проблемна: атрибути автора визначаються не ключем відео напряму, а через `author_id`. Звідси транзитивний ланцюжок `id → author_id → author_username, author_email`, який і є порушенням 3NF.

Зверніть увагу: у таблиці **немає жодних обмежень** (FK, CHECK) — це частина «хвороби»: денормалізовані копії нічого не захищають.

**Наповнення даними** (ті самі відео та автори, що в головній схемі — денорм-копія існуючих даних):

```sql
INSERT INTO "VideoDenormalized" (...) VALUES
    ('b2c3d4e5-0001-...', 'PostgreSQL Tutorial for Beginners', ..., 'denys_dev', 'denys@example.com',
     'postgresql,database,tutorial,beginners', 'Tech/Databases'),
    ... -- 5 рядків
```

---

## Діагностика — запити-діагнози

**Діагноз 1: пошук по списку — LIKE-хак:**

```sql
SELECT title, tags FROM "VideoDenormalized"
WHERE tags LIKE '%database%';
```

Запит працює, але крихкий: підрядковий збіг знайде і `database` всередині `databases`; індекс неможливий; унікальність тега не забезпечити; порядок тегів у списку ламає точне порівняння.

**Діагноз 2: дублі довідника автора:**

```sql
SELECT author_username, author_email, COUNT(*) AS videos
FROM "VideoDenormalized"
GROUP BY author_username, author_email;
```

Email кожного автора повторюється в кожному його відео. Зміна email = оновлення всіх рядків автора; пропустив один (збій, паралельна вставка) — у базі два email одного автора, і нічого про це не повідомить: constraint-ів немає. Це **аномалія оновлення** наживо.

**Діагноз 3: два факти в комірці:**

```sql
SELECT title, split_part(category_and_subcategory, '/', 1) AS category
FROM "VideoDenormalized"
WHERE split_part(category_and_subcategory, '/', 1) = 'Tech';
```

Запит «усі відео категорії Tech» змушений **різати рядок щоразу** — симптом того, що дані не атомарні.

---

## Окрема демонстрація порушення 2NF

У `VideoDenormalized` первинний ключ простий (`id`), тому **часткова залежність там неможлива за визначенням**: частини ключа просто немає. Щоб показати справжнє порушення 2NF, потрібен складений ключ. Для цього у скрипті тимчасово створюється таблиця:

```sql
CREATE TABLE "VideoTagDenormalized" (
    video_id        UUID NOT NULL,
    tag_name        VARCHAR(50) NOT NULL,
    video_title     VARCHAR(255) NOT NULL,
    video_url       VARCHAR(500) NOT NULL,
    tag_description VARCHAR(255) NOT NULL,
    PRIMARY KEY (video_id, tag_name)
);
```

Її мінімальні функціональні залежності:

```text
(video_id, tag_name) → video_title, video_url, tag_description
video_id             → video_title, video_url
tag_name             → tag_description
```

Перший рядок — залежність від повного ключа. Але другий і третій — **часткові залежності**: неключові атрибути залежать лише від частини складеного ключа. Саме тому таблиця перебуває в 1NF, але не в 2NF. Аномалія видна відразу: якщо у відео кілька тегів, `video_title` і `video_url` повторюються в кожному рядку; зміна назви відео змушує оновлювати кілька рядків.

Нормалізація полягає в декомпозиції без втрат на три проєкції:

```sql
-- відео: video_id → video_title, video_url
SELECT DISTINCT video_id, video_title, video_url
FROM "VideoTagDenormalized";

-- тег: tag_name → tag_description
SELECT DISTINCT tag_name, tag_description
FROM "VideoTagDenormalized";

-- зв'язок M:N: тільки повний складений ключ
SELECT video_id, tag_name
FROM "VideoTagDenormalized";
```

У фінальній схемі ці проєкції концептуально відповідають вже існуючим `Video`, `Tag` та `VideoTag`: атрибути відео лишаються у `Video`, ідентичність тега — у `Tag`, а чиста пара ключів — у `VideoTag`. Атрибут `tag_description` потрібен лише для навчального контрприкладу часткової залежності, тому в робочу схему його не переносимо. Демонстраційна таблиця після перевірки видаляється — це навчальний контрприклад, а не частина робочої схеми.

---

## Нормалізація — лікування

**Крок 1: зв'язок багато-до-багатьох для тегів.**

```sql
CREATE TABLE IF NOT EXISTS "Tag" (
    id   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS "VideoTag" (
    video_id UUID NOT NULL REFERENCES "Video"(id) ON DELETE CASCADE,
    tag_id   UUID NOT NULL REFERENCES "Tag"(id) ON DELETE CASCADE,
    PRIMARY KEY (video_id, tag_id)
);
```

`Tag` — довідник: ім'я тега унікальне і живе один раз. `VideoTag` — junction-таблиця зі складеним первинним ключем: пара (video_id, tag_id) і є ідентичність зв'язку — окремий id не потрібен. CASCADE з обох боків — сиріт не буває.

**Крок 2: ALTER-хірургія на живій таблиці.**

Золоте правило міграції: **спочатку ADD нового, потім перенесення даних, і лише потім DROP старого** — порушиш порядок, втратиш дані.

```sql
-- 2a. ADD атомарних колонок (спочатку нове)
ALTER TABLE "VideoDenormalized" ADD COLUMN category    VARCHAR(50);
ALTER TABLE "VideoDenormalized" ADD COLUMN subcategory VARCHAR(50);

-- 2b. Перенесення даних: split_part ріже 'Tech/Databases'
UPDATE "VideoDenormalized"
SET category    = split_part(category_and_subcategory, '/', 1),
    subcategory = split_part(category_and_subcategory, '/', 2);

-- 2c. DROP старого (лише після перевірки перенесення)
ALTER TABLE "VideoDenormalized" DROP COLUMN category_and_subcategory;
ALTER TABLE "VideoDenormalized" DROP COLUMN author_username;
ALTER TABLE "VideoDenormalized" DROP COLUMN author_email;
ALTER TABLE "VideoDenormalized" DROP COLUMN tags;

-- 2d. Таблиця здорова
ALTER TABLE "VideoDenormalized" RENAME TO "VideoFixed";
```

`split_part('Tech/Databases', '/', 1)` = 'Tech' — функція розрізає рядок за роздільником і бере N-ту частину. Транзитивні атрибути автора видаляються — вони живуть у User. Складена колонка категорії розрізана на дві атомарні.

**Крок 3: наповнення M:N.**

```sql
INSERT INTO "Tag" (name) VALUES
    ('postgresql'), ('database'), ('tutorial'), ('beginners'),
    ('gaming'), ('eldenring'), ('rpg'), ('bossfight'),
    ('cooking'), ('pasta'), ('italian'), ('recipe'),
    ('travel'), ('tokyo'), ('japan'), ('nightwalk'),
    ('music'), ('guitar'), ('cover')
ON CONFLICT (name) DO NOTHING;

INSERT INTO "VideoTag" (video_id, tag_id)
SELECT v.id, t.id
FROM "Video" v
CROSS JOIN "Tag" t
WHERE (v.title = 'PostgreSQL Tutorial for Beginners'
       AND t.name IN ('postgresql', 'database', 'tutorial', 'beginners'))
   OR (...)
ON CONFLICT DO NOTHING;
```

19 тегів у довідник; зв'язки — через `CROSS JOIN` з умовою: він дає всі пари відео×тег, `WHERE` залишає правильні 19 зв'язків — один запит замість ручного перебору. `ON CONFLICT DO NOTHING` робить скрипт **ідемпотентним**: повторний прогін не падає і не створює дублів.

---

## Проміжні етапи нормалізації — таблиці, атрибути, ключі

Щоб процес був видний не лише як набір ALTER-команд, зведемо переходи у явні реляційні схеми.

| Етап | Таблиці та атрибути | Ключі | Статус / проблема |
|---|---|---|---|
| Початковий денормалізований стан | `VideoDenormalized(id, title, url, views, author_id, author_username, author_email, tags, category_and_subcategory)` | PK: `id` | Не 1NF: `tags` — список, `category_and_subcategory` — два факти в одній комірці; додатково є транзитивна залежність автора |
| Перехід до 1NF | `VideoFixed(id, title, url, views, author_id, author_username, author_email, category, subcategory)`; `Tag(id, name)`; `VideoTag(video_id, tag_id)` | PK: `VideoFixed.id`; PK: `Tag.id`; PK: `(video_id, tag_id)` | Значення атомарні: теги винесені в M:N, категорія й підкатегорія розділені. Але в `VideoFixed` ще лишаються `author_username`/`author_email` |
| Перехід до 2NF | Для складеного ключа використано контрприклад `VideoTagDenormalized(video_id, tag_name, video_title, video_url, tag_description)` | PK: `(video_id, tag_name)` | Порушення 2NF: `video_title, video_url` залежать лише від `video_id`, а `tag_description` — лише від `tag_name` |
| Результат 2NF | Проєкції `Video(video_id, video_title, video_url)`, `Tag(tag_name, tag_description)`, `VideoTag(video_id, tag_name)` | PK: `video_id`; PK: `tag_name`; PK: `(video_id, tag_name)` | Неключові атрибути залежать від повного ключа свого відношення; часткові залежності усунені |
| Перехід до 3NF | `VideoFixed(id, title, url, views, author_id, category, subcategory)` + існуюча `User(id, email, username, ...)` | PK: `VideoFixed.id`; FK: `author_id → User.id` | `author_username` і `author_email` видалені з відео: вони належать `User`, тому транзитивного ланцюжка `id → author_id → email` більше немає |
| Фінальна схема | `User`, `Video`, `Comment`, `Like`, `Subscription`, `Tag`, `VideoTag` | Усі PK/FK показані у `normalized_schema.sql` та ER-діаграмі | 3NF: атомарність є, часткові залежності усунені, транзитивні залежності розірвані |

Важливий нюанс: `VideoFixed` — лише демонстраційна «вилікувана» копія, а не нова робоча таблиця платформи. У реальній схемі `Video` і так не містив атрибутів автора; саме тому після демонстрації `VideoFixed` видаляється, а `Tag`/`VideoTag` лишаються як коректне розширення моделі тегів.

---

## Верифікація — дані не втрачені, переупаковані

**1. Відео з тегами — чесний JOIN замість LIKE-хака:**

```sql
SELECT v.title, t.name AS tag
FROM "Video" v
INNER JOIN "VideoTag" vt ON v.id = vt.video_id
INNER JOIN "Tag" t ON vt.tag_id = t.id
ORDER BY v.title, t.name;
```

19 рядків — той самий інформаційний контент, що був у списках через кому, тепер через індексований JOIN.

**2. Атомарні категорія/підкатегорія:**

```sql
SELECT title, category, subcategory FROM "VideoFixed"
ORDER BY category, subcategory;
```

Без розрізання рядків: 'Tech' і 'Databases' — окремі колонки.

**3. Email автора — з першоджерела:**

```sql
SELECT v.title, u.username, u.email
FROM "VideoFixed" v
JOIN "User" u ON u.id = v.author_id;
```

Email живе в одному місці — у User; JOIN повертає завжди актуальне значення.

**4. Топ тегів — чесний COUNT по junction:**

```sql
SELECT t.name, COUNT(vt.video_id) AS video_count
FROM "Tag" t
LEFT JOIN "VideoTag" vt ON vt.tag_id = t.id
GROUP BY t.name
ORDER BY video_count DESC, t.name;
```

---

## Фінальна нормалізована схема

Після лікування робоча схема складається з семи таблиць: п'ять базових (`User`, `Video`, `Comment`, `Like`, `Subscription`) плюс дві таблиці для правильно змодельованих тегів (`Tag`, `VideoTag`). Оновлена ER-діаграма:

<div style="text-align: center;">

<img src="screenshots/er_normalized.png" alt="ER-діаграма фінальної нормалізованої схеми" style="width: 100%; max-width: 800px;">

</div>

Канонічний DDL збережено у файлі `normalized_schema.sql`. Він містить `DROP TABLE IF EXISTS` для контрольованого перестворення схеми на тестовій базі та фінальні `CREATE TABLE` усіх семи таблиць із первинними ключами, зовнішніми ключами, `CHECK` і `UNIQUE`. Це окремий артефакт саме для вимоги лабораторної: показати кінцеву структуру таблиць у 3NF, а не лише кроки ALTER-демонстрації.

```bash
# лише на окремій тестовій базі — скрипт перестворює таблиці
psql -U postgres -d videohub_test -f normalized_schema.sql
```

---

## Скріншоти

Оновлена ER-діаграма фінальної нормалізованої схеми (додано Tag та VideoTag):

<div style="text-align: center;">

<img src="screenshots/er_normalized.png" alt="ER-діаграма нормалізованої схеми VideoHub" style="width: 100%; max-width: 800px;">

</div>

Карта обмежень схеми (PK, FK, CHECK, UNIQUE всіх таблиць):

<div style="text-align: center;">

<img src="screenshots/schema_constraints.png" alt="Карта обмежень схеми" style="width: 100%; max-width: 800px;">

</div>

Перевірка 1NF — колонок-масивів немає (порожній результат = доказ):

<div style="text-align: center;">

<img src="screenshots/nf_check_arrays.png" alt="1NF: 0 масивів" style="width: 100%; max-width: 800px;">

</div>

Перевірка 3NF — у Video тільки author_id:

<div style="text-align: center;">

<img src="screenshots/nf_check_author_column.png" alt="3NF: тільки author_id" style="width: 100%; max-width: 800px;">

</div>

«Хвора» таблиця — три діагнози в одній таблиці:

<div style="text-align: center;">

<img src="screenshots/denormalized_table.png" alt="VideoDenormalized: теги списком, категорія через слеш, дублі автора" style="width: 100%; max-width: 800px;">

</div>

Діагностика — LIKE-хак по списку тегів:

<div style="text-align: center;">

<img src="screenshots/diagnosis_like_hack.png" alt="Пошук по списку через LIKE" style="width: 100%; max-width: 800px;">

</div>

Діагностика — дублі довідника автора (аномалія оновлення):

<div style="text-align: center;">

<img src="screenshots/diagnosis_author_duplicates.png" alt="Дублі автора в кожному відео" style="width: 100%; max-width: 800px;">

</div>

Перенесення даних — split_part розрізав категорію (дані в обох формах):

<div style="text-align: center;">

<img src="screenshots/split_part_transfer.png" alt="Перенесення: старе + нове" style="width: 100%; max-width: 800px;">

</div>

Здорова таблиця після RENAME — атомарні колонки, без транзитивних дублів:

<div style="text-align: center;">

<img src="screenshots/video_fixed.png" alt="VideoFixed після нормалізації" style="width: 100%; max-width: 800px;">

</div>

Контроль наповнення M:N — рівно 19 зв'язків:

<div style="text-align: center;">

<img src="screenshots/tags_junction_count.png" alt="COUNT VideoTag = 19" style="width: 100%; max-width: 800px;">

</div>

Верифікація — відео з тегами через JOIN (той самий контент):

<div style="text-align: center;">

<img src="screenshots/verify_video_tags.png" alt="Відео+теги через два JOIN" style="width: 100%; max-width: 800px;">

</div>

Верифікація — email автора з першоджерела:

<div style="text-align: center;">

<img src="screenshots/verify_email_source.png" alt="Email з User через JOIN" style="width: 100%; max-width: 800px;">

</div>

---

## Будь які припущення чи обмеження

**1. Порушення створені навмисно.**

Головна схема VideoHub нормалізована за дизайном (перевірено запитами). Щоб продемонструвати, від чого захищають нормальні форми, створено «хвору» таблицю з трьома порушеннями: два порушення 1NF (теги списком, категорія з підкатегорією в комірці) та одне порушення 3NF (атрибути автора транзитивно через автора). Це навчальний приклад, а не частина робочої схеми.

**2. «Хвора» таблиця без обмежень.**

VideoDenormalized не має FK та CHECK — це частина демонстрації: денормалізовані копії нічого не захищають, цілісність тримається лише на дисципліні коду. Нормальна форма + обмеження = цілісність структурою.

**3. Порядок ALTER-міграції.**

Золоте правило застосовано буквально: ADD нових колонок → перенесення даних через split_part → перевірка перенесення → DROP старих → RENAME. Порушення порядку (DROP до перенесення) знищило б джерело даних — тому порядок не стилістика, а вимога безпеки.

**4. Ідемпотентність наповнення.**

ON CONFLICT DO NOTHING у вставці тегів і зв'язків плюс CREATE TABLE IF NOT EXISTS для Tag/VideoTag роблять повторний прогін демонстрації безпечним: дані не дублюються, а існуючі довідник та junction не перестворюються хибно.

**5. VideoTag посилається на головний Video.**

Junction-таблиця побудована на справжніх відео головної схеми (FK → "Video"), а не на копіях — зв'язки живуть на першоджерелі. Після демонстрації таблиця VideoFixed видалена; Tag та VideoTag лишились як легітимне розширення схеми (теги тепер змодельовані правильно).

**6. Додаткова таблиця для 2NF тимчасова.**

`VideoTagDenormalized` створюється лише для чесної демонстрації часткової залежності на складеному ключі `(video_id, tag_name)`. Вона не є частиною кінцевої схеми й видаляється одразу після перевірки декомпозиції.

**7. normalized_schema.sql — перестворення, а не міграція наживо.**

Фінальний DDL-файл починається з `DROP TABLE IF EXISTS`, бо його задача — чисто відтворити кінцеву 3NF-структуру на тестовій базі. Для живої еволюції даних правильний підхід показаний окремо: ADD → перенесення → перевірка → DROP, а не руйнівне пересоздання таблиць.
