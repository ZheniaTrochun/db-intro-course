# Лабораторна робота №5: Нормалізація бази даних

**Виконали:** студенти групи ІМ-55  
Матвіїв Ростислав Степанович, Фалінський Костянтин Павлович  
**Предметна область:** Ігрова онлайн-платформа (схема ЛР №2)

---

## 1. Аудит початкової схеми (ЛР №2) та функціональні залежності (ФЗ)

Початкова схема з лабораторної роботи №2 складається з 6 таблиць: `Server`, `Player`, `Item`, `Player_Inventory`, `Match`, `Match_Player`.

Нижче наведено **мінімальний набір функціональних залежностей (мінімальне покриття)**, кандидатні ключі та визначення найвищої нормальної форми для кожної таблиці початкової схеми.

### 1.1. Таблиця `Server`
- **Схема:** `Server(server_id [PK], name [UQ], region, max_capacity)`
- **Кандидатні ключі:** `server_id`, `name`.
- **Мінімальний набір ФЗ:**
  - `server_id → name, region, max_capacity`
  - `name → server_id` *(залежності `name → region` та `name → max_capacity` виводяться транзитивно через `server_id`, тому не входять до мінімального покриття)*
- **Найвища нормальна форма:** **3НФ (BCNF)**. Усі атрибути атомарні (1НФ), первинний ключ простий (2НФ), транзитивні залежності між неключовими атрибутами відсутні (`region` не визначає `max_capacity`, оскільки сервери одного регіону `Europe` мають різну місткість: `15000`, `12000`, `5000`). Декомпозиція не потрібна.

---

### 1.2. Таблиця `Player`
- **Схема:** `Player(player_id [PK], server_id [FK], nickname [UQ], email [UQ], created_at, level, rating)`
- **Кандидатні ключі:** `player_id`, `nickname`, `email`.
- **Мінімальний набір ФЗ:**
  - `player_id → server_id, nickname, email, created_at, level, rating`
  - `nickname → player_id`
  - `email → player_id`
- **Найвища нормальна форма:** **3НФ (BCNF)**. Усі поля атомарні, первинний ключ простий, жоден неключовий атрибут не визначає інший (`level` та `rating` незалежні). Декомпозиція не потрібна.

---

### 1.3. Таблиця `Match`
- **Схема:** `Match(match_id [PK], server_id [FK], match_date, duration)`
- **Кандидатний ключ:** `match_id`.
- **Мінімальний набір ФЗ:**
  - `match_id → server_id, match_date, duration`
- **Найвища нормальна форма:** **3НФ (BCNF)**. Порушень 1НФ–3НФ немає, декомпозиція не потрібна.

---

### 1.4. Таблиця `Player_Inventory`
- **Схема:** `Player_Inventory(player_id [PK, FK], item_id [PK, FK], quantity, item_level, acquired_date)`
- **Кандидатний ключ:** складений `(player_id, item_id)`.
- **Мінімальний набір ФЗ:**
  - `(player_id, item_id) → quantity, item_level, acquired_date`
- **Найвища нормальна форма:** **3НФ (BCNF)**. Усі неключові атрибути мають повну функціональну залежність від усього складеного ключа (кількість, рівень екземпляра та дата отримання належать конкретному гравцю для конкретного предмета). Часткові та транзитивні залежності відсутні.

---

### 1.5. Таблиця `Match_Player`
- **Схема:** `Match_Player(match_id [PK, FK], player_id [PK, FK], result, score, resources_earned, kills, deaths)`
- **Кандидатний ключ:** складений `(match_id, player_id)`.
- **Мінімальний набір ФЗ:**
  - `(match_id, player_id) → result, score, resources_earned, kills, deaths`
- **Найвища нормальна форма:** **3НФ (BCNF)**. Кожен неключовий атрибут залежить від обох частин складеного ключа (у межах одного матчу різні гравці мають різні результати — наприклад, `Victory` та `Defeat` у матчі №1). Часткові та транзитивні залежності відсутні.

---

### 1.6. Таблиця `Item` (проблемна таблиця)
- **Схема:** `Item(item_id [PK], name [UQ], category, characteristics)`
- **Кандидатні ключі:** `item_id`, `name`.
- **Початковий мінімальний набір ФЗ:**
  - `item_id → name, category, characteristics`
  - `name → item_id`
- **Найвища нормальна форма:** **Ненормалізована форма (UNF / нижче 1НФ)**.

#### Виявлені порушення та аномалії в таблиці `Item`:
Атрибут `characteristics TEXT` зберігає **неатомарний список різнорідних фактів** через кому. Наприклад:
- `Napoli`: `'Heavy Cruiser, Caliber: 254mm, Speed: 35.5 knots, Exhaust Smoke Generator'`
- `Schlieffen`: `'Battleship, Caliber: 420mm, Secondary Battery Range: 12.5km, Torpedoes'`

В одному текстовому рядку змішані два різні типи даних:
1. Підклас предмета (`Heavy Cruiser`, `Battleship`, `Super Cruiser`, `Special Fleet Commander`, `Crafting Currency`), який транзитивно визначає глобальну категорію `category` (`Ship`, `Character`, `Resource`).
2. Повторювана група характеристик у форматі `назва характеристики: значення + одиниця виміру`.

**Чому схема не відповідає 1НФ, 2НФ та 3НФ (аномалії):**
- **Порушення 1НФ (неатомарність та повторювана група):** неможливо фільтрувати чи сортувати предмети за окремою характеристикою (наприклад, калібром чи швидкістю) засобами SQL без парсингу тексту.
- **Прихована часткова залежність (блокує 2НФ після розгортання характеристик):** одиниця виміру (`mm`, `knots`, `km`, `%`) залежить лише від назви характеристики, а не від пари `(предмет, характеристика)`.
- **Прихована транзитивна залежність (блокує 3НФ):** `item_id → class_name → category` (клас `Heavy Cruiser` завжди належить до категорії `Ship`).
- **Аномалія оновлення:** перейменування одиниці виміру (`knots` → `kts`) або категорії класу вимагає ручного редагування багатьох рядків із ризиком неузгодженості.
- **Аномалія вставки:** неможливо додати новий тип характеристики або клас предмета до каталогу без створення конкретного предмета в `Item`.
- **Аномалія видалення:** видалення єдиного предмета певного класу (наприклад, `Commander_X`) знищує факт належності класу `Special Fleet Commander` до категорії `Character`.

### Висновок аудиту початкової схеми
Оскільки нормальна форма бази даних визначається за **найнижчою нормальною формою** серед усіх її таблиць, початкова схема ЛР №2 знаходиться у **ненормалізованій формі (UNF)** через таблицю `Item`.

---

## 2. Покрокова нормалізація таблиці `Item` (UNF → 1НФ → 2НФ → 3НФ)

### Крок 0. Початковий стан (UNF)
- **`Item`**(`item_id` [PK], `name` [UQ], `category`, `characteristics`)

Атрибут `characteristics` містить повторювану групу значень, що порушує 1НФ.

---

### Крок 1. Приведення до першої нормальної форми (1НФ)

**Перетворення:** усуваємо багатозначний текстовий стовпець `characteristics` і повторювану групу. Виділяємо підклас предмета в окремий атомарний атрибут `class_name`, а кожну окрему характеристику розгортаємо в окремий рядок з атомарними полями `characteristic_name`, `char_value`, `unit`.

Отримуємо проміжне відношення **`Item_1NF`** зі складеним первинним ключем `(item_id, characteristic_name)`:
- **`Item_1NF`**(`item_id` [PK], `characteristic_name` [PK], `item_name`, `class_name`, `category`, `char_value`, `unit`)

**Мінімальний набір ФЗ для `Item_1NF`:**
1. `item_id → item_name, class_name` *(часткова залежність від частини складеного PK)*
2. `item_name → item_id` *(альтернативний детермінант)*
3. `class_name → category` *(транзитивна залежність: `item_id → class_name → category`; залежність `item_id → category` не включається до мінімального покриття, оскільки виводиться транзитивно)*
4. `characteristic_name → unit` *(часткова залежність від другої частини складеного PK)*
5. `(item_id, characteristic_name) → char_value` *(повна ФЗ від усього складеного PK)*

**Яку аномалію усунуто:** усі значення стали атомарними (1НФ досягнуто), з'явилася можливість звертатися до окремих характеристик.  
**Чому схема ще не в 2НФ:** таблиця має складений ключ `(item_id, characteristic_name)`, але містить **часткові залежності**:
- `item_name`, `class_name`, `category` залежать лише від `item_id` і дублюються для кожної характеристики того самого предмета.
- `unit` залежить лише від `characteristic_name` і дублюється для кожного предмета з такою характеристикою.

---

### Крок 2. Приведення до другої нормальної форми (2НФ)

**Перетворення:** усуваємо часткові залежності шляхом декомпозиції `Item_1NF` на три таблиці за детермінантами `item_id`, `characteristic_name` та `(item_id, characteristic_name)`. Для довідника характеристик вводимо сурогатний ключ `characteristic_id`.

Отримуємо таблиці у **2НФ**:
1. **`Item_2NF`**(`item_id` [PK], `name` [UQ], `class_name`, `category`)
   - ФЗ: `item_id → name, class_name`; `name → item_id`; `class_name → category`.
2. **`Characteristic`**(`characteristic_id` [PK], `name` [UQ], `unit`)
   - ФЗ: `characteristic_id → name, unit`; `name → characteristic_id`.
3. **`Item_Characteristic`**(`item_id` [PK, FK → `Item_2NF.item_id`], `characteristic_id` [PK, FK → `Characteristic.characteristic_id`], `char_value`)
   - ФЗ: `(item_id, characteristic_id) → char_value`.

**Які аномалії усунуто:** атрибути предмета більше не дублюються на кожну характеристику, а назва характеристики та її одиниця виміру `unit` зберігаються рівно один раз у довіднику `Characteristic`.  
**Чому схема ще не в 3НФ:** таблиці `Characteristic` та `Item_Characteristic` вже відповідають 3НФ, але в **`Item_2NF`** залишилася **транзитивна залежність** між неключовими атрибутами:
- `item_id → class_name → category`

Неключовий атрибут `class_name` однозначно визначає неключовий атрибут `category` (наприклад, `Heavy Cruiser` завжди має категорію `Ship`, а `Special Fleet Commander` — `Character`), що зберігає аномалії вставки, оновлення та видалення для зв'язку «клас → категорія».

---

### Крок 3. Приведення до третьої нормальної форми (3НФ)

**Перетворення:** усуваємо транзитивну залежність `item_id → class_name → category`, виносячи пару `(class_name, category)` в окрему таблицю-довідник **`Item_Class`** із сурогатним ключем `class_id`, а в таблиці **`Item`** залишаємо зовнішній ключ `class_id`.

Отримуємо фінальний набір нормалізованих таблиць у **3НФ (BCNF)**:
1. **`Item_Class`**(`class_id` [PK], `class_name` [UQ], `category`)
   - ФЗ: `class_id → class_name, category`; `class_name → class_id`.
2. **`Item`**(`item_id` [PK], `name` [UQ], `class_id` [FK → `Item_Class.class_id`])
   - ФЗ: `item_id → name, class_id`; `name → item_id`.
3. **`Characteristic`**(`characteristic_id` [PK], `name` [UQ], `unit`)
   - ФЗ: `characteristic_id → name, unit`; `name → characteristic_id`.
4. **`Item_Characteristic`**(`item_id` [PK, FK → `Item.item_id`], `characteristic_id` [PK, FK → `Characteristic.characteristic_id`], `char_value`)
   - ФЗ: `(item_id, characteristic_id) → char_value`.

**Які аномалії усунуто:**
- Кожен факт зберігається рівно один раз (`class_name → category` у `Item_Class`, `name → unit` у `Characteristic`, значення параметра у `Item_Characteristic`).
- Можна додати новий клас предметів (наприклад, `Destroyer` категорії `Ship`) або нову характеристику без створення предметів у `Item` (усунуто аномалію вставки).
- Зміна назви категорії чи одиниці виміру виконується в одному рядку довідника (усунуто аномалію оновлення).
- Видалення предмета не знищує довідникові дані про класи та характеристики (усунуто аномалію видалення).

---

## 3. Оригінальний та перероблений дизайн таблиці `Item` (`ALTER TABLE`)

### Порівняння структури

| Версія | Структура таблиць |
| :--- | :--- |
| **До нормалізації (ЛР №2)** | `Item(item_id [PK], name [UQ], category, characteristics)` |
| **Після нормалізації (3НФ)** | `Item_Class(class_id [PK], class_name [UQ], category)`<br>`Item(item_id [PK], name [UQ], class_id [FK])`<br>`Characteristic(characteristic_id [PK], name [UQ], unit)`<br>`Item_Characteristic(item_id [PK, FK], characteristic_id [PK, FK], char_value)` |

### Команди міграції (`ALTER TABLE`) для зміненої таблиці `Item`

Після створення нових таблиць `Item_Class`, `Characteristic`, `Item_Characteristic` та перенесення даних зміна існуючої таблиці `Item` виконується наступними командами `ALTER TABLE`:

```sql
-- 1. Додаємо зовнішній ключ class_id у таблицю Item
ALTER TABLE Item
    ADD COLUMN class_id INTEGER;

-- 2. Заповнюємо class_id відповідно до класу кожного предмета
UPDATE Item
SET class_id = CASE item_id
    WHEN 1 THEN 1 -- Heavy Cruiser
    WHEN 2 THEN 2 -- Battleship
    WHEN 3 THEN 3 -- Super Cruiser
    WHEN 4 THEN 4 -- Special Fleet Commander
    WHEN 5 THEN 5 -- Crafting Currency
END;

-- 3. Робимо class_id обов'язковим, додаємо FK та видаляємо денормалізовані стовпці
ALTER TABLE Item
    ALTER COLUMN class_id SET NOT NULL,
    ADD CONSTRAINT fk_item_class
        FOREIGN KEY (class_id) REFERENCES Item_Class(class_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    DROP COLUMN category,
    DROP COLUMN characteristics;
```

---

## 4. Фінальна схема бази даних у 3НФ

Після завершення нормалізації база даних складається з **9 таблиць**, кожна з яких перебуває у **3НФ (BCNF)** (повний DDL/DML-скрипт міститься у файлі `Lab_5_Matviiv_Falinsky_IM-55.sql`):

1. **`Server`**(`server_id` [PK], `name` [UQ], `region`, `max_capacity`) — ігрові сервери *(без змін)*.
2. **`Player`**(`player_id` [PK], `server_id` [FK → `Server.server_id`], `nickname` [UQ], `email` [UQ], `created_at`, `level`, `rating`) — облікові записи гравців *(без змін)*.
3. **`Item_Class`**(`class_id` [PK], `class_name` [UQ], `category`) — довідник класів предметів *(нова таблиця)*.
4. **`Item`**(`item_id` [PK], `name` [UQ], `class_id` [FK → `Item_Class.class_id`]) — каталог предметів *(нормалізовано до 3НФ)*.
5. **`Characteristic`**(`characteristic_id` [PK], `name` [UQ], `unit`) — довідник характеристик та одиниць виміру *(нова таблиця)*.
6. **`Item_Characteristic`**(`item_id` [PK, FK → `Item.item_id`], `characteristic_id` [PK, FK → `Characteristic.characteristic_id`], `char_value`) — значення характеристик предметів *(нова таблиця зв'язку M:N)*.
7. **`Player_Inventory`**(`player_id` [PK, FK → `Player.player_id`], `item_id` [PK, FK → `Item.item_id`], `quantity`, `item_level`, `acquired_date`) — інвентар гравців *(без змін)*.
8. **`Match`**(`match_id` [PK], `server_id` [FK → `Server.server_id`], `match_date`, `duration`) — проведені матчі *(без змін)*.
9. **`Match_Player`**(`match_id` [PK, FK → `Match.match_id`], `player_id` [PK, FK → `Player.player_id`], `result`, `score`, `resources_earned`, `kills`, `deaths`) — статистика участі гравців у матчах *(без змін)*.

### Перевірка цілісності та збереження даних
- **Декомпозиція без втрат (Lossless-Join):** усі 5 предметів та 12 значень їхніх характеристик з ЛР №2 повністю відновлюються запитом `3.1` (`INNER JOIN` таблиць `Item`, `Item_Class`, `Item_Characteristic`, `Characteristic`).
- **Реляційний пошук:** запит `3.2` підтверджує можливість фільтрації предметів за окремою характеристикою (`Caliber`), що було неможливо в ненормалізованій схемі.
- **Посилальна цілісність:** обмеження зовнішніх ключів успішно застосовані в PostgreSQL (`pgAdmin 4`), а запит `3.3` підтверджує повну сумісність з таблицею `Player_Inventory`.