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

Використовуючи схему VideoHub з Lab 2, провести аналіз нормалізації: визначити функціональні залежності, оцінити нормальну форму кожної таблиці (1NF, 2NF, 3NF), знайти надлишковість та аномалії й виконати нормалізацію — послідовний перехід 1NF → 2NF → 3NF з матеріалізацією кожного проміжного етапу.

**Чим ця лаба відрізняється від попередніх:**

Лаби 1–4 щось будували: модель (Lab 1), схему (Lab 2), операції (Lab 3), аналітику (Lab 4). Тут — перевірка якості того, що збудоване. Оскільки головна схема нормалізована за дизайном (доведено запитами нижче), порушення створюються навмисно в одній таблиці — і ця сама таблиця проходить увесь конвейєр нормалізації від ненормалізованого стану до 3NF, а результати переносяться у робочу схему.

**Ключові поняття:**

- **Функціональна залежність (A → B)** — значення A однозначно визначає B
- **1NF** — атомарні значення: у комірці одне значення, не список і не складений факт
- **2NF** — неключові атрибути залежать від усього ключа (актуально для складених PK)
- **3NF** — неключовий атрибут не залежить від іншого неключового (без транзитивних залежностей)
- **Декомпозиція без втрат** — розбиття таблиці на проєкції так, що JOIN відтворює оригінал точно

---

## Порядок запуску і перевірки

```bash
psql -U postgres -d videohub -f queries.sql
```

Скрипт виконується повністю згори донизу, порядок критичний: перевірки 1NF/2NF/3NF поточної схеми → створення ненормалізованої `VideoDenormalized` → запити-діагнози аномалій → **конвейєр нормалізації однієї таблиці: UNF → 1NF → 2NF → 3NF** з матеріалізацією кожного етапу окремою таблицею → перенесення результатів у робочу схему (`ALTER` для `Video`, довідник `Tag` + junction `VideoTag`) → фінальна верифікація, що дані не втрачені. Очікуваний результат кожного кроку вказаний у коментарях файлу й у відповідних розділах звіту; фактичні виводи psql наведені в тексті.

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

---

## Функціональні залежності початкової схеми

Позначення `A → B` означає: якщо два рядки мають однакове значення `A`, вони зобов'язані мати однакове значення `B`. Нижче — **мінімальне покриття** (мінімальний набір) нетривіальних залежностей: залежності, які виводяться з наведених за транзитивністю, окремо не повторюються. Тривіальні залежності виду `A → A` не виписуються.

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

**Найвища нормальна форма початкової схеми: 3NF.** Це не формальне твердження «на око», а наслідок трьох перевірок вище: значення атомарні (1NF), у композитних ключах `Like`/`Subscription` неключовий `created_at` залежить від повної пари (2NF), а атрибути автора не транзитивно дублюються у `Video` (3NF). Жодних часткових чи транзитивних залежностей, які заважали б нормалізації до 2NF чи 3NF, у початковій схемі не виявлено — таблиці не потребують змін.

Саме тому для демонстрації порушень і конвейєра нормалізації далі створюється окрема денормалізована таблиця на копії реальних даних: робоча схема вже нормалізована, а вимога лабораторної — показати сам процес переходу між формами.

---

## UNF — ненормалізована таблиця

Одна таблиця з трьома діагнозами, на копії реальних даних платформи:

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

1. **`tags` списком через кому** — повторювана група, порушення 1NF: у комірці список, а не одне значення
2. **`category_and_subcategory` = 'Tech/Databases'** — порушення 1NF: два факти в одній комірці
3. **`author_username`, `author_email`** — транзитивна залежність `id → author_id → username/email`, порушення 3NF

**Функціональні залежності (мінімальне покриття):**

```text
id        → title, url, views, author_id, tags, category_and_subcategory
author_id → author_username, author_email
```

Зверніть увагу: `author_username` і `author_email` **не входять** у залежність від `id` — бо вони виводяться транзитивно через `author_id`, а мінімальне покриття не містить виведених залежностей. Саме другий рядок і є коренем транзитивної проблеми: атрибути автора визначаються не ключем відео напряму, а через `author_id`.

У таблиці **немає жодних обмежень** (FK, CHECK) — це частина «хвороби»: денормалізовані копії нічого не захищають, цілісність тримається лише на дисципліні коду.

**Найвища нормальна форма таблиці: відсутня (не 1NF)** — через неатомарні атрибути `tags` та `category_and_subcategory`. Порушення 2NF на цьому етапі з'явиться пізніше — воно структурно потребує складеного ключа, який виникне саме під час переходу до 1NF.

---

## Діагностика — аномалії до лікування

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

## Конвейєр нормалізації: UNF → 1NF → 2NF → 3NF

Далі та сама таблиця проходить усі етапи послідовно. Кожен етап **матеріалізований окремими таблицями** з атрибутами та ключами — не описаний абстрактно, а створений у базі і перевірений запитами.

### Зведена карта етапів

| Етап | Таблиці та атрибути | Ключі | Статус / проблема |
|---|---|---|---|
| UNF (початковий стан) | `VideoDenormalized(id, title, url, views, author_id, author_username, author_email, tags, category_and_subcategory)` | PK: `id` | **Не 1NF:** `tags` — повторювана група, `category_and_subcategory` — два факти в комірці; плюс транзитивна залежність автора |
| 1NF | `VideoFlat(video_id, tag_name, title, url, views, author_id, author_username, author_email, category, subcategory)` | PK: `(video_id, tag_name)` | Усі значення атомарні. Але ключ став складеним, і атрибути відео залежать лише від `video_id` — **часткові залежності, порушення 2NF**; плюс транзитивна залежність автора |
| 2NF | `VideoMain(video_id, title, url, views, author_id, author_username, author_email, category, subcategory)`; `VideoTagLink(video_id, tag_name)` | PK: `VideoMain.video_id`; PK: `(video_id, tag_name)` | Часткові залежності усунені: атрибути відео зберігаються один раз. Але в `VideoMain` лишилася **транзитивна** `video_id → author_id → username/email` — порушення 3NF |
| 3NF | `VideoFinal(video_id, title, url, views, category, subcategory, author_id)`; `Author(author_id, username, email)`; `VideoTagLink(video_id, tag_name)` | PK: `VideoFinal.video_id`; PK: `Author.author_id`; FK: `author_id → Author`; PK: `(video_id, tag_id)`-пара | У кожній таблиці неключові атрибути залежать лише від ключа свого відношення — **3NF досягнуто** |

### Етап 1: перехід до 1NF

Два підкроки: розділити складений атрибут і розгорнути повторювану групу.

**Крок 1NF-a: складений атрибут розрізається на місці через ALTER.** Золоте правило міграції: спочатку ADD нового, потім перенесення даних, і лише потім DROP старого — порушиш порядок, втратиш дані.

```sql
ALTER TABLE "VideoDenormalized" ADD COLUMN category    VARCHAR(50);
ALTER TABLE "VideoDenormalized" ADD COLUMN subcategory VARCHAR(50);

UPDATE "VideoDenormalized"
SET category    = split_part(category_and_subcategory, '/', 1),
    subcategory = split_part(category_and_subcategory, '/', 2);

ALTER TABLE "VideoDenormalized" DROP COLUMN category_and_subcategory;
```

`split_part('Tech/Databases', '/', 1)` = 'Tech' — функція розрізає рядок за роздільником і бере N-ту частину.

**Крок 1NF-b: повторювана група розгортається в рядки.** Класичне правило 1NF: один рядок на одне значення групи. Побічний ефект — атрибути відео повторюються у кожному рядку своєї групи, а ключ стає складеним:

```sql
CREATE TABLE "VideoFlat" AS
SELECT
    id              AS video_id,
    trim(unnest(string_to_array(tags, ','))) AS tag_name,
    title, url, views,
    author_id, author_username, author_email,
    category, subcategory
FROM "VideoDenormalized";

ALTER TABLE "VideoFlat" ADD PRIMARY KEY (video_id, tag_name);

DROP TABLE "VideoDenormalized";  -- увесь вміст переупакований у VideoFlat
```

`unnest(string_to_array(tags, ','))` ріже список на елементи і розгортає їх у рядки: 5 рядків UNF-таблиці стають **19 рядками** — по одному на кожну пару (відео, тег).

**Стан 1NF і його функціональні залежності (мінімальне покриття):**

```text
video_id  → title, url, views, author_id, category, subcategory
author_id → author_username, author_email
```

Ключ таблиці — складений `(video_id, tag_name)`. Але перша залежність тримається лише на **`video_id` — частині ключа**: це і є **часткова залежність**, пряме порушення 2NF. Воно видно наживо — атрибути відео дублюються в кожному тезі:

```sql
SELECT video_id, title, COUNT(*) AS duplicated_rows
FROM "VideoFlat"
GROUP BY video_id, title
HAVING COUNT(*) > 1;
```

```text
 video_id   |                title                | duplicated_rows
------------+-------------------------------------+-----------------
 ...0001    | PostgreSQL Tutorial for Beginners   |               4
 ...0002    | Elden Ring — Final Boss Fight       |               4
 ...0003    | How to Make Perfect Pasta Carbonara |               4
 ...0004    | Exploring Tokyo — Shibuya at Night  |               4
 ...0005    | Acoustic Guitar Cover — Wonderwall  |               3
```

Назва одного відео записана 4 рази. Перейменування відео змушує оновлювати кілька рядків — класична аномалія оновлення через часткову залежність.

### Етап 2: перехід до 2NF

Декомпозиція за детермінантом часткової залежності `video_id`: усе, що залежить лише від відео, йде в окрему таблицю; зв'язок лишається чистою парою ключа.

```sql
CREATE TABLE "VideoMain" AS
SELECT DISTINCT video_id, title, url, views,
       author_id, author_username, author_email, category, subcategory
FROM "VideoFlat";

ALTER TABLE "VideoMain" ADD PRIMARY KEY (video_id);

CREATE TABLE "VideoTagLink" AS
SELECT video_id, tag_name
FROM "VideoFlat";

ALTER TABLE "VideoTagLink" ADD PRIMARY KEY (video_id, tag_name);

DROP TABLE "VideoFlat";
```

`DISTINCT` згортає повтори: 19 рядків стають **5 рядками** — кожен факт про відео зберігається один раз.

**Доведення декомпозиції без втрат.** Це не декларація, а перевірка: JOIN двох проєкцій мусить відтворити `VideoFlat` точно. Порівнюємо множини рядків в обидва боки через `EXCEPT`:

```sql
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
```

```text
     check_direction      | rows_diff
--------------------------+-----------
 flat_minus_reconstructed |         0
 reconstructed_minus_flat |         0
```

**0 і 0** — жоден факт не втрачено і не вигадано: декомпозиція без втрат доведена множинним порівнянням, а не припущенням.

**Стан 2NF і його залежності:**

```text
VideoMain:    video_id  → title, url, views, author_id, category, subcategory
              author_id → author_username, author_email   ← транзитивна!
VideoTagLink: неключових атрибутів немає — порушень бути не може
```

Часткові залежності усунені — 2NF досягнуто. Але в `VideoMain` лишився транзитивний ланцюжок `video_id → author_id → author_username, author_email`: атрибути автора залежать не від ключа відео напряму, а через інший неключовий атрибут. Це останнє порушення — 3NF.

### Етап 3: перехід до 3NF

Декомпозиція за детермінантом `author_id`: атрибути автора виокремлюються у власне відношення, відео лишається лише з посиланням:

```sql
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
```

На відміну від хворої таблиці, тут з'являється **зовнішній ключ**: відео не може посилатися на неіснуючого автора — цілісність захищена структурою, а не дисципліною коду.

**Фінальний стан 3NF і залежності:**

```text
Author:       author_id → username, email
VideoFinal:   video_id  → title, url, views, category, subcategory, author_id
VideoTagLink: (немає неключових атрибутів)
```

У кожному відношенні неключові атрибути залежать від ключа, усього ключа і нічого крім ключа. **3NF досягнуто.**

**Верифікація 3NF — факти з першоджерела:**

```sql
SELECT v.title, a.username, a.email
FROM "VideoFinal" v
JOIN "Author" a ON a.author_id = v.author_id
ORDER BY v.title;
```

Email живе в одному рядку таблиці `Author`; JOIN повертає завжди актуальне значення. Контроль повноти по тегах:

```text
 tags_per_video: 4, 4, 4, 4, 3  — загалом 19, як і було у списках UNF-таблиці
```

**Припущення моделі:** `category` і `subcategory` — незалежні атрибути відео: підкатегорія не визначає категорію (одна й та сама підкатегорія може належати різним категоріям, наприклад «Live» у «Gaming» і в «Music»). Тому їхня спільна присутність у `VideoFinal` не створює транзитивної залежності. Якби бізнес-правило було іншим («кожна підкатегорія належить рівно одній категорії»), знадобилося б ще одне виокремлення — довідник `Subcategory(subcategory, category)`.

---

## Перенесення результатів у робочу схему

Конвейєр доведено на копії даних. Тепер робоча схема отримує реальні зміни — нормалізація лишає слід у структурі платформи:

**1. `Video` набуває атомарних категорії й підкатегорії (ALTER):**

```sql
ALTER TABLE "Video" ADD COLUMN IF NOT EXISTS category    VARCHAR(50);
ALTER TABLE "Video" ADD COLUMN IF NOT EXISTS subcategory VARCHAR(50);

UPDATE "Video" v
SET category = vf.category, subcategory = vf.subcategory
FROM "VideoFinal" vf
WHERE v.id = vf.video_id;
```

```text
UPDATE 5

 id         |                title                | category | subcategory
------------+-------------------------------------+----------+-------------
 ...0001    | PostgreSQL Tutorial for Beginners   | Tech     | Databases
 ...0002    | Elden Ring — Final Boss Fight       | Gaming   | RPG
 ...0003    | How to Make Perfect Pasta Carbonara | Cooking  | Italian
 ...0004    | Exploring Tokyo — Shibuya at Night  | Travel   | Japan
 ...0005    | Acoustic Guitar Cover — Wonderwall  | Music    | Cover
```

**2. Теги моделюються довідником і junction-таблицею:**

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

`Tag` — довідник: ім'я тега унікальне і живе один раз. `VideoTag` — junction зі складеним первинним ключем: пара `(video_id, tag_id)` і є ідентичність зв'язку — окремий id не потрібен. CASCADE з обох боків — сиріт не буває.

**3. Зв'язки наповнюються напряму з результату конвейєра** — `VideoTagLink` уже містить точні пари, жоден перебір не потрібен:

```sql
INSERT INTO "VideoTag" (video_id, tag_id)
SELECT l.video_id, t.id
FROM "VideoTagLink" l
JOIN "Tag" t ON t.name = l.tag_name
ON CONFLICT DO NOTHING;
```

```text
INSERT 0 19

 links
-------
    19
```

Рівно 19 зв'язків — стільки ж, скільки було значень у списках UNF-таблиці: інформаційний контент збережено повністю. `ON CONFLICT DO NOTHING` робить скрипт ідемпотентним: повторний прогін не падає і не створює дублів.

**4. Прибирання демонстраційних таблиць** — конвейєр завершено, результати перенесені:

```sql
DROP TABLE "VideoFinal";   -- спочатку той, хто має FK
DROP TABLE "Author";
DROP TABLE "VideoTagLink";
```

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
SELECT title, category, subcategory FROM "Video"
ORDER BY category, subcategory;
```

Без розрізання рядків: 'Tech' і 'Databases' — окремі колонки, запит за категорією — просте порівняння з індексом.

**3. Email автора — з першоджерела:**

```sql
SELECT v.title, u.username, u.email
FROM "Video" v
JOIN "User" u ON u.id = v.author_id
ORDER BY v.title;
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

Після нормалізації робоча схема складається з семи таблиць: п'ять базових (`User`, `Video`, `Comment`, `Like`, `Subscription`) плюс дві таблиці для правильно змодельованих тегів (`Tag`, `VideoTag`); таблиця `Video` розширена атомарними `category`/`subcategory`. Оновлена ER-діаграма:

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

Оновлена ER-діаграма фінальної нормалізованої схеми (Tag, VideoTag, category/subcategory у Video):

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

Контроль наповнення M:N — рівно 19 зв'язків:

<div style="text-align: center;">

<img src="screenshots/tags_junction_count.png" alt="COUNT VideoTag = 19" style="width: 100%; max-width: 800px;">

</div>

Верифікація — відео з тегами через JOIN (той самий контент):

<div style="text-align: center;">

<img src="screenshots/verify_video_tags.png" alt="Відео+теги через два JOIN" style="width: 100%; max-width: 800px;">

</div>

---

## Будь які припущення чи обмеження

**1. Порушення створені навмисно.**

Головна схема VideoHub нормалізована за дизайном (перевірено запитами, доведено в розділі аналізу). Тому ненормалізований стан відтворено на копії реальних даних — і ця копія проходить увесь конвейєр UNF → 1NF → 2NF → 3NF з матеріалізацією кожного етапу. Проміжні таблиці конвейєра після перенесення результатів у робочу схему видаляються: вони документують процес, а не є частиною фінальної моделі.

**2. «Хвора» таблиця без обмежень.**

VideoDenormalized не має FK та CHECK — це частина демонстрації: денормалізовані копії нічого не захищають, цілісність тримається лише на дисципліні коду. Нормальна форма + обмеження = цілісність структурою.

**3. Незалежність category та subcategory.**

У моделі прийнято, що підкатегорія не визначає категорію — це два незалежні атрибути відео. За іншого бізнес-правила («підкатегорія належить рівно одній категорії») коректна 3NF вимагала б окремого довідника `Subcategory(subcategory, category)` з FK у Video.

**4. Порядок ALTER-міграції.**

Золоте правило застосовано буквально: ADD нових колонок → перенесення даних через split_part → перевірка перенесення → DROP старих. Порушення порядку (DROP до перенесення) знищило б джерело даних — тому порядок не стилістика, а вимога безпеки.

**5. Ідемпотентність наповнення.**

ON CONFLICT DO NOTHING у вставці тегів і зв'язків плюс CREATE TABLE IF NOT EXISTS для Tag/VideoTag роблять повторний прогін демонстрації безпечним: дані не дублюються, а існуючі довідник та junction не перестворюються хибно.

**6. VideoTag посилається на головний Video.**

Junction-таблиця побудована на справжніх відео головної схеми (FK → "Video"), а не на копіях — зв'язки живуть на першоджерелі. Пари для наповнення взяті напряму з результату конвейєра (VideoTagLink), тому вони збігаються з доведеною нормалізацією один в один.

**7. normalized_schema.sql — перестворення, а не міграція наживо.**

Фінальний DDL-файл починається з `DROP TABLE IF EXISTS`, бо його задача — чисто відтворити кінцеву 3NF-структуру на тестовій базі. Для живої еволюції даних правильний підхід показаний окремо: ADD → перенесення → перевірка → DROP, а не руйнівне пересоздання таблиць.
