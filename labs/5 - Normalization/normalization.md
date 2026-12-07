# Лабораторна робота 5: Нормалізація бази даних (1NF -> 2NF -> 3NF)

**Виконали, група ІМ-51**:
- Демент’єв Микита Сергійович;
- Вигівський Артем Дмитрович;
- Євстаф’єв Євген Євгенович.

## 1. Аналіз початкової схеми (`lab2.sql`) та виявлені недоліки

Початкова база даних системи відстеження медіа-контенту складається з 11 таблиць:
* Батьківські сутності: `Genre`, `Studio`, `Person`, `Characters`, `UserData`, `MediaItem`.
* Зв'язуючі таблиці: `MediaGenre`, `MediaStudio`, `MediaStaff`, `MediaCharacters`, `UserMediaStats`.

### Виявлені потенційні аномалії та надлишковість:
1. Дублювання категоріальних текстових значень (аномалії вставки, оновлення та видалення):
   * У таблиці `MediaItem` стовпці `type` (`'TV'`, `'Movie'`, `'OVA'`, `'ONA'`, `'Manga'`, `'Light Novel'`) та `status` (`'Finished'`, `'Ongoing'`, `'Announced'`) зберігаються у вигляді повторюваних рядків `VARCHAR(30)`, контрольованих лише через `CHECK`.
   * У таблиці `UserMediaStats` аналогічно дублюється рядок `user_status` (`'Watching'`, `'Completed'`, `'On-Hold'`, `'Dropped'`, `'Plan to Watch'`).
   * У таблиці `MediaStaff` назва посади `role` (`'Director'`, `'Storyboard Artist'`) зберігається як довільний текст `VARCHAR(100)` без таблиці-довідника.
   * Наслідки (аномалії):
     * *Аномалія оновлення:* якщо потрібно перейменувати статус `'On-Hold'` на `'Paused'`, доведеться змінювати всі відповідні рядки в `UserMediaStats` і переписувати `CHECK`-обмеження схеми.
     * *Аномалія вставки:* неможливо додати нову офіційну роль у `MediaStaff` без прив'язки до конкретного тайтла та людини; у `MediaStaff` можливі дублікати через різний регістр (`'Director'` та `'director'`).
     * *Аномалія видалення:* видалення останнього тайтла певного типу чи персоналу з певною роллю призводить до втрати інформації про існування такої категорії в системі.
2. Змішування двох різних зв'язків у таблиці `MediaCharacters` (порушення 2NF при розширенні атрибутів):
   * Початкова таблиця одночасно фіксує і появу персонажа в тайтлі (`title_id, character_id`), і актора, який його озвучує (`person_id`). Через те, що `person_id` входить до первинного ключа (`PRIMARY KEY (title_id, character_id, person_id)`), неможливо додати персонажа в мангу або ранобе, де взагалі немає актора озвучування (`NULL` у первинному ключі заборонений). А якщо одного персонажа озвучують кілька сейю (різними мовами), інформація про його участь у тайтлі дублюється.

---

## 2. Функціональні залежності (ФЗ) початкової схеми (мінімальний набір)

### Батьківські таблиці:
* `Genre(genre_id, genre_name)`:
  * `genre_id → genre_name` (первинний ключ: `genre_id`; кандидатний ключ: `genre_name`)
* `Studio(studio_id, studio_name, establishment_date)`:
  * `studio_id → studio_name, establishment_date`
  * `studio_name → studio_id`
* `Person(person_id, full_name, birth_date, biography)`:
  * `person_id → full_name, birth_date, biography`
* `Characters(character_id, character_name, character_description)`:
  * `character_id → character_name, character_description`
* `UserData(user_id, user_name, user_description)`:
  * `user_id → user_name, user_description`
  * `user_name → user_id`
* `MediaItem(title_id, title_name, type, release_date, status, score, synopsis)`:
  * `title_id → title_name, type, release_date, status, score, synopsis`
  * Транзитивна / доменна залежність категоріальних атрибутів: `type → параметри/опис формату`, `status → опис стану виходу`.

### Зв'язуючі таблиці:
* `MediaGenre(title_id, genre_id)`:
  * `{title_id, genre_id} → ∅` (усі атрибути входять до складеного PK)
* `MediaStudio(title_id, studio_id)`:
  * `{title_id, studio_id} → ∅`
* `MediaStaff(title_id, person_id, role)`:
  * `{title_id, person_id, role} → ∅` (проблема: текстовий атрибут `role` входить у ключ і дублюється без довідника)
* `MediaCharacters(title_id, character_id, person_id)`:
  * `{title_id, character_id, person_id} → ∅`
  * При додаванні ролі персонажа в межах тайтла (`character_role`: `Main` / `Supporting`) виникає часткова залежність: `{title_id, character_id} → character_role` (залежить лише від частини ключа `{title_id, character_id, person_id}`).
* `UserMediaStats(user_id, title_id, user_score, user_status)`:
  * `{user_id, title_id} → user_score, user_status`
  * Доменна залежність: `user_status → опис статусу перегляду`.

---

## 3. Оцінка поточної нормальної форми та покрокова нормалізація (1NF -> 2NF -> 3NF)

### Вихідний стан (1NF)
Усі таблиці початкової схеми перебувають у першій нормальній формі (1NF):
* Кожен стовпець містить лише атомарні (неподільні) значення.
* Відсутні повторювані групи стовпців або масиви значень в одній клітинці.
* Кожна таблиця має визначений первинний ключ.

### Перехід до Другої нормальної форми (2NF)
Таблиця перебуває в 1NF і жоден неключовий атрибут не залежить лише від частини складеного первинного ключа (відсутні часткові залежності).

1. Таблиці з простим PK (`Genre`, `Studio`, `Person`, `Characters`, `UserData`, `MediaItem`) та таблиця `UserMediaStats(user_id, title_id, user_score, user_status)` вже відповідають 2NF, оскільки `user_score` та `user_status` залежать від усього ключа `{user_id, title_id}`.
2. Декомпозиція `MediaCharacters` (усунення часткової залежності та змішування зв'язків):
   * Оригінальний вигляд:
     * `MediaCharacters(title_id [PK, FK], character_id [PK, FK], person_id [PK, FK])`
   * Проблема: факт появи персонажа в тайтлі та його роль (`character_role`) залежать лише від `{title_id, character_id}`, тоді як актор озвучування (`person_id`) та мова (`language`) є окремим зв'язком.
   * Оновлений вигляд:
     * `MediaCharacters(title_id [PK, FK], character_id [PK, FK], character_role)` - фіксує участь персонажа в тайтлі та його роль (`Main` / `Supporting`).
     * `CharacterVoiceCast(title_id [PK, FK], character_id [PK, FK], person_id [PK, FK], language)` - фіксує акторів озвучування для персонажа в конкретному тайтлі (посилається складеним FK на `MediaCharacters`).
   * Яку аномалію усуває: тепер можна додавати персонажів у тайтли без озвучування (манга, ранобе), а при наявності кількох сейю різними мовами інформація про роль персонажа не дублюється.

### Перехід до Третьої нормальної форми (3NF)
Таблиця має бути в 2NF і не містити транзитивних залежностей (неключові атрибути не повинні залежати від інших неключових атрибутів, а повторювані доменні довідники виносяться в окремі сутності для усунення надлишковості).

1. Нормалізація `MediaItem` (винесення `type` та `status` у довідники):
   * Оригінальний вигляд:
     * `MediaItem(title_id [PK], title_name, type, release_date, status, score, synopsis)`
   * Оновлений вигляд:
     * `MediaType(type_id [PK], type_name [UNIQUE])`
     * `MediaStatus(status_id [PK], status_name [UNIQUE])`
     * `MediaItem(title_id [PK], title_name, type_id [FK], release_date, status_id [FK], score, synopsis)`
   * Яку аномалію усуває: усуває дублювання рядків `'TV'`, `'Finished'` тощо; зміна назви типу чи статусу виконується в одному рядку довідника замість масового оновлення `MediaItem`.

2. Нормалізація `UserMediaStats` (винесення `user_status` у довідник):
   * Оригінальний вигляд:
     * `UserMediaStats(user_id [PK, FK], title_id [PK, FK], user_score, user_status)`
   * Оновлений вигляд:
     * `WatchStatus(status_id [PK], status_name [UNIQUE])`
     * `UserMediaStats(user_id [PK, FK], title_id [PK, FK], user_score, status_id [FK])`
   * Яку аномалію усуває: прибирає текстове дублювання статусів перегляду та дозволяє додавати нові статуси без зміни структури `UserMediaStats`.

3. Нормалізація `MediaStaff` (винесення `role` у довідник):
   * Оригінальний вигляд:
     * `MediaStaff(title_id [PK, FK], person_id [PK, FK], role [PK])`
   * Оновлений вигляд:
     * `StaffRole(role_id [PK], role_name [UNIQUE])`
     * `MediaStaff(title_id [PK, FK], person_id [PK, FK], role_id [PK, FK])`
   * Яку аномалію усуває: запобігає появі дублікатів ролей через різний регістр/опечатки (`'Director'` vs `'director'`) та дозволяє зберігати перелік посад незалежно від наявності призначень.

---

## 4. Команди `ALTER TABLE` для міграції існуючої схеми до 3NF

Нижче наведено DDL-команди модифікації початкових таблиць (`MediaItem`, `UserMediaStats`, `MediaStaff`, `MediaCharacters`):

```sql
CREATE TABLE MediaType (
    type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE MediaStatus (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE WatchStatus (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE StaffRole (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE
);


INSERT INTO MediaType (type_name)
SELECT DISTINCT type FROM MediaItem WHERE type IS NOT NULL
ON CONFLICT (type_name) DO NOTHING;

INSERT INTO MediaStatus (status_name)
SELECT DISTINCT status FROM MediaItem WHERE status IS NOT NULL
ON CONFLICT (status_name) DO NOTHING;

INSERT INTO WatchStatus (status_name)
SELECT DISTINCT user_status FROM UserMediaStats WHERE user_status IS NOT NULL
ON CONFLICT (status_name) DO NOTHING;

INSERT INTO StaffRole (role_name)
SELECT DISTINCT role FROM MediaStaff WHERE role IS NOT NULL
ON CONFLICT (role_name) DO NOTHING;

-- переносимо ID в mediaitem

ALTER TABLE MediaItem
    ADD COLUMN IF NOT EXISTS type_id INTEGER REFERENCES MediaType(type_id) ON DELETE RESTRICT,
    ADD COLUMN IF NOT EXISTS status_id INTEGER REFERENCES MediaStatus(status_id) ON DELETE RESTRICT;

UPDATE MediaItem m
SET type_id = mt.type_id
FROM MediaType mt
WHERE m.type = mt.type_name;

UPDATE MediaItem m
SET status_id = ms.status_id
FROM MediaStatus ms
WHERE m.status = ms.status_name;

ALTER TABLE MediaItem
    ALTER COLUMN type_id SET NOT NULL,
    ALTER COLUMN status_id SET NOT NULL,
    DROP COLUMN type,
    DROP COLUMN status;

--

ALTER TABLE UserMediaStats
    ADD COLUMN status_id INTEGER REFERENCES WatchStatus(status_id) ON DELETE RESTRICT;

UPDATE UserMediaStats ums
SET status_id = ws.status_id
FROM WatchStatus ws
WHERE ums.user_status = ws.status_name;

ALTER TABLE UserMediaStats
    ALTER COLUMN status_id SET NOT NULL,
    DROP COLUMN user_status;

-- 

ALTER TABLE MediaStaff
    DROP CONSTRAINT mediastaff_pkey,
    ADD COLUMN role_id INTEGER REFERENCES StaffRole(role_id) ON DELETE RESTRICT;

UPDATE MediaStaff ms
SET role_id = sr.role_id
FROM StaffRole sr
WHERE ms.role = sr.role_name;

ALTER TABLE MediaStaff
    ALTER COLUMN role_id SET NOT NULL,
    DROP COLUMN role,
    ADD PRIMARY KEY (title_id, person_id, role_id);

--

ALTER TABLE MediaCharacters RENAME TO CharacterVoiceCast;

CREATE TABLE MediaCharacters (
    title_id INTEGER NOT NULL REFERENCES MediaItem(title_id) ON DELETE CASCADE,
    character_id INTEGER NOT NULL REFERENCES Characters(character_id) ON DELETE CASCADE,
    character_role VARCHAR(20) NOT NULL DEFAULT 'Main' CHECK (character_role IN ('Main', 'Supporting')),
    PRIMARY KEY (title_id, character_id)
);

-- 

INSERT INTO MediaCharacters (title_id, character_id)
SELECT DISTINCT title_id, character_id
FROM CharacterVoiceCast;

ALTER TABLE CharacterVoiceCast
    DROP CONSTRAINT mediacharacters_title_id_fkey,
    DROP CONSTRAINT mediacharacters_character_id_fkey,
    ADD COLUMN language VARCHAR(30) NOT NULL DEFAULT 'Japanese',
    ADD CONSTRAINT fk_media_characters
        FOREIGN KEY (title_id, character_id)
        REFERENCES MediaCharacters(title_id, character_id) ON DELETE CASCADE;
```

---

## 5. Структура бази даних в 3NF

Після нормалізації схема містить 16 таблиць у Третій нормальній формі:
* Довідники (6): `MediaType, MediaStatus, WatchStatus, StaffRole, Genre, Studio`.
* Основні сутності (4): `MediaItem, Person, Characters, UserData`.
* Зв'язуючі таблиці (6): `MediaGenre, MediaStudio, MediaStaff, MediaCharacters, CharacterVoiceCast, UserMediaStats`.

Повний DDL-скрипт (`DROP TABLE, CREATE TABLE` з усіма `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` та `CHECK` обмеженнями) і тестові дані містяться у файлі `lab5.sql`.