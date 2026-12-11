::: {style="text-align: center; font-size: 22px; margin-top: 60px;"}
Міністерство освіти і науки України

Національний технічний університет України

«Київський політехнічний інститут імені Ігоря Сікорського»

Факультет інформатики та обчислювальної техніки

Кафедра обчислювальної техніки
:::

::: {style="text-align: center; margin-top: 120px;"}
```{=html}
<h1 style="font-size: 30px;">
```
Лабораторна робота №5
```{=html}
</h1>
```
```{=html}
<h2 style="font-size: 24px;">
```
з дисципліни «Бази даних»
```{=html}
</h2>
```
:::

::: {style="text-align: right; margin-top: 120px; font-size: 18px;"}
`<strong>`{=html}Виконав:`</strong>`{=html}`<br>`{=html} Чакун
Олександр`<br>`{=html} студент групи ІМ-о51`<br>`{=html} номер у списку
групи: 18`<br>`{=html}`<br>`{=html}

`<strong>`{=html}Перевірив:`</strong>`{=html}`<br>`{=html} Русінов В.В.
:::

::: {style="text-align: center; margin-top: 120px; font-size: 22px;"}
Київ 2026
:::

------------------------------------------------------------------------

## Тема та мета роботи

Тема лабораторної роботи --- нормалізація реляційної бази даних
VideoHub.

Метою роботи є дослідження першої, другої та третьої нормальних форм,
виявлення неатомарних значень, часткових і транзитивних функціональних
залежностей, а також усунення надлишковості даних шляхом декомпозиції
таблиць. У роботі послідовно показано початкову денормалізовану
структуру, перехід до 1NF, 2NF та 3NF і отримання фінальної
нормалізованої схеми.

------------------------------------------------------------------------

## Початкова схема VideoHub

База даних VideoHub моделює роботу відеохостингової платформи. Основними
таблицями є `users`, `videos`, `comments`, `video_likes` та
`subscriptions`. Початкова схема вже розділяє основні сутності, тому для
наочного дослідження нормалізації до таблиці `videos` тимчасово
додається поле `category_list`.

У `category_list` декілька категорій одного відео зберігаються як одне
текстове значення. Наприклад, для відео `C# Basics` використовується
значення `Programming,C#`, а для `PostgreSQL Intro` ---
`Databases,PostgreSQL`.

Для демонстрації також створюється таблиця `video_catalog_raw`, яка
містить ідентифікатор відео, його назву, ідентифікатор автора, ім'я
автора та список категорій.

``` sql
ALTER TABLE videos ADD COLUMN IF NOT EXISTS category_list TEXT;

UPDATE videos
SET category_list = CASE video_id
    WHEN '10000000-0000-0000-0000-000000000001' THEN 'Programming,C#'
    WHEN '10000000-0000-0000-0000-000000000002' THEN 'Databases,PostgreSQL'
    WHEN '10000000-0000-0000-0000-000000000003' THEN 'Databases,Design'
    WHEN '10000000-0000-0000-0000-000000000004' THEN 'Tools,Git'
    WHEN '10000000-0000-0000-0000-000000000005' THEN 'Databases,SQL'
    WHEN '10000000-0000-0000-0000-000000000006' THEN 'Databases,Prisma'
    ELSE 'Other'
END;

DROP TABLE IF EXISTS video_catalog_raw CASCADE;

CREATE TABLE video_catalog_raw AS
SELECT
    v.video_id,
    v.title,
    v.user_id AS author_id,
    u.username AS author_username,
    v.category_list
FROM videos v
JOIN users u ON u.user_id = v.user_id;

SELECT *
FROM video_catalog_raw
ORDER BY title;
```

На скріншоті видно, що для семи відео значення `category_list` містять
декілька категорій в одному полі. Така структура є зручною для
демонстрації проблеми, але не відповідає вимогам першої нормальної
форми.

`<img src="screenshots/01_raw_table.png" style="width: 100%; max-width: 800px;">`{=html}

------------------------------------------------------------------------

## Перша нормальна форма --- 1NF

Перша нормальна форма вимагає, щоб кожне поле таблиці містило одне
атомарне значення. Значення `Programming,C#`, `Databases,PostgreSQL` або
`Tools,Git` не є атомарними, оскільки фактично містять по дві категорії.

Для переходу до 1NF використовується функція PostgreSQL
`regexp_split_to_table`, яка розділяє текстовий список категорій на
окремі рядки. Створюється таблиця `video_catalog_1nf`, а її складеним
первинним ключем стає пара `(video_id, category_name)`.

``` sql
DROP TABLE IF EXISTS video_catalog_1nf CASCADE;

CREATE TABLE video_catalog_1nf AS
SELECT
    r.video_id,
    r.title,
    r.author_id,
    r.author_username,
    btrim(category_name) AS category_name
FROM video_catalog_raw r
CROSS JOIN LATERAL regexp_split_to_table(r.category_list, ',') AS category_name;

ALTER TABLE video_catalog_1nf
ADD CONSTRAINT pk_video_catalog_1nf PRIMARY KEY (video_id, category_name);

SELECT *
FROM video_catalog_1nf
ORDER BY title, category_name;
```

Після виконання запиту отримано 13 рядків. Наприклад, замість одного
значення `Programming,C#` для відео `C# Basics` створено два окремі
рядки з категоріями `C#` і `Programming`. Таким чином кожне поле
`category_name` містить лише одне значення.

`<img src="screenshots/02_1nf.png" style="width: 100%; max-width: 800px;">`{=html}

------------------------------------------------------------------------

## Друга нормальна форма --- 2NF

У таблиці `video_catalog_1nf` первинний ключ складається з двох
атрибутів: `(video_id, category_name)`. При цьому атрибути `title`,
`author_id` та `author_username` залежать тільки від `video_id`, а не
від усього складеного ключа. Це є частковою функціональною залежністю і
порушує вимоги 2NF.

Для усунення цієї проблеми дані розділяються на дві таблиці. `video_2nf`
зберігає інформацію про саме відео, а `video_category_2nf` --- зв'язок
між відео та назвою категорії.

``` sql
DROP TABLE IF EXISTS video_category_2nf CASCADE;
DROP TABLE IF EXISTS video_2nf CASCADE;

CREATE TABLE video_2nf AS
SELECT DISTINCT
    video_id,
    title,
    author_id,
    author_username
FROM video_catalog_1nf;

ALTER TABLE video_2nf
ADD PRIMARY KEY (video_id);

CREATE TABLE video_category_2nf AS
SELECT
    video_id,
    category_name
FROM video_catalog_1nf;

ALTER TABLE video_category_2nf
ADD PRIMARY KEY (video_id, category_name);
```

Після декомпозиції таблиця `video_2nf` містить сім рядків --- по одному
для кожного відео. Назва та дані автора більше не повторюються для
кожної категорії.

``` sql
SELECT *
FROM video_2nf
ORDER BY title;
```

`<img src="screenshots/03_2nf_video.png" style="width: 100%; max-width: 800px;">`{=html}

Окрема таблиця `video_category_2nf` містить 13 зв'язків між відео та
категоріями.

``` sql
SELECT *
FROM video_category_2nf
ORDER BY video_id, category_name;
```

`<img src="screenshots/04_2nf_categories.png" style="width: 100%; max-width: 800px;">`{=html}

------------------------------------------------------------------------

## Третя нормальна форма --- 3NF

Після переходу до 2NF у демонстраційній таблиці залишається транзитивна
залежність:

`video_id → author_id → author_username`.

Ім'я автора визначається не безпосередньо ідентифікатором відео, а
ідентифікатором користувача. У базі VideoHub інформація про користувача
вже зберігається в таблиці `users`, тому дублювати `author_username` у
таблиці відео немає потреби.

Для категорій створюється окрема таблиця `categories`. Оскільки одне
відео може належати до декількох категорій, а одна категорія може бути
пов'язана з декількома відео, між `videos` та `categories` існує зв'язок
M:N. Він реалізується через асоціативну таблицю `video_categories`.

``` sql
CREATE TABLE IF NOT EXISTS categories (
    category_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(80) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE IF NOT EXISTS video_categories (
    video_id UUID NOT NULL REFERENCES videos(video_id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(category_id) ON DELETE CASCADE,
    PRIMARY KEY (video_id, category_id)
);

INSERT INTO categories (name)
SELECT DISTINCT category_name
FROM video_category_2nf
ON CONFLICT (name) DO NOTHING;

INSERT INTO video_categories (video_id, category_id)
SELECT
    vc.video_id,
    c.category_id
FROM video_category_2nf vc
JOIN categories c ON c.name = vc.category_name
ON CONFLICT DO NOTHING;
```

Після перенесення даних тимчасове денормалізоване поле `category_list`
більше не потрібне і видаляється командою `ALTER TABLE`.

``` sql
ALTER TABLE videos
DROP COLUMN IF EXISTS category_list;

SELECT *
FROM categories
ORDER BY name;
```

У таблиці `categories` отримано 10 унікальних категорій. Кожна категорія
має власний UUID, унікальну назву та необов'язковий опис.

`<img src="screenshots/05_alter_table.png" style="width: 100%; max-width: 800px;">`{=html}

------------------------------------------------------------------------

## Функціональні залежності

У початковому демонстраційному каталозі можна виділити такі залежності:

-   `video_id → title, author_id, category_list`;
-   `author_id → author_username`;
-   `video_id → author_username` транзитивно через `author_id`.

Після переходу до 1NF список категорій перетворюється на окремі атомарні
значення. Після переходу до 2NF атрибути відео відокремлюються від
складеного зв'язку `(video_id, category_name)`. Після переходу до 3NF
дані користувача беруться з `users`, а категорії зберігаються в окремій
таблиці `categories`.

У результаті кожен неключовий атрибут залежить від ключа своєї таблиці,
а зайве дублювання даних усунуто.

------------------------------------------------------------------------

## Усунення аномалій

Нормалізація дозволила усунути основні аномалії роботи з даними.

**Аномалія оновлення.** У денормалізованій структурі ім'я автора
повторюється в декількох рядках. Після нормалізації ім'я користувача
зберігається тільки в `users`, тому для його зміни достатньо оновити
один запис.

**Аномалія вставки.** У фінальній схемі нову категорію можна додати до
`categories` незалежно від створення нового відео.

**Аномалія видалення.** Видалення одного зв'язку з `video_categories` не
призводить до видалення самої категорії та не впливає на інші відео, які
її використовують.

------------------------------------------------------------------------

## Фінальна нормалізована схема

Після нормалізації до існуючої схеми VideoHub додано дві таблиці:

-   `categories(category_id, name, description)`;
-   `video_categories(video_id, category_id)`.

`categories` зберігає унікальні категорії. `video_categories` є
асоціативною таблицею для зв'язку M:N між `videos` та `categories`. Поля
`video_id` і `category_id` одночасно утворюють складений первинний ключ
і є зовнішніми ключами.

Правильність фінальної структури перевіряється запитом з декількома
`JOIN`:

``` sql
SELECT
    v.video_id,
    v.title,
    u.username AS author,
    c.name AS category
FROM video_categories vc
JOIN videos v ON v.video_id = vc.video_id
JOIN users u ON u.user_id = v.user_id
JOIN categories c ON c.category_id = vc.category_id
ORDER BY v.title, c.name;
```

Запит повертає 13 рядків. Для кожного відео відображається автор і кожна
пов'язана категорія. Дані отримуються з окремих нормалізованих таблиць,
тому поле `category_list` більше не використовується.

`<img src="screenshots/06_normalized.png" style="width: 100%; max-width: 800px;">`{=html}

------------------------------------------------------------------------

## Висновок

У лабораторній роботі було послідовно продемонстровано нормалізацію
даних VideoHub до третьої нормальної форми. Спочатку було створено
денормалізований приклад із декількома категоріями в одному полі. Для
виконання 1NF значення категорій було розділено на окремі атомарні
записи. Для виконання 2NF усунуто часткові залежності шляхом розділення
даних відео та зв'язків із категоріями. Для виконання 3NF усунуто
транзитивну залежність даних автора та створено окремі таблиці
`categories` і `video_categories`.

У результаті зменшено дублювання даних, усунуто аномалії вставки,
оновлення та видалення, а структура бази даних стала більш узгодженою та
придатною для подальшого розвитку VideoHub.
