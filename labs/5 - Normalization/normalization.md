# Лабораторна робота №5: Нормалізація бази даних

**Виконали:** студенти групи ІМ-55  
Матвіїв Ростислав Степанович, Фалінський Костянтин Павлович  
**Предметна область:** Ігрова онлайн-платформа (схема ЛР №2)

---

## 1. Аудит початкової схеми (ЛР №2) та функціональні залежності (ФЗ)

Початкова схема з лабораторної роботи №2 складається з 6 таблиць: `Server`, `Player`, `Item`, `Player_Inventory`, `Match`, `Match_Player`.

Нижче наведено **мінімальний набір функціональних залежностей (мінімальне покриття)** та визначення найвищої нормальної форми для кожної таблиці початкової схеми.

### 1.1. Таблиця `Server`
**Атрибути:** `Server(server_id [PK], name [UQ], region, max_capacity)`  
**Кандидатні ключі:** `server_id`, `name`.  
**Мінімальні ФЗ:**
- `server_id → name, region, max_capacity`
- `name → server_id`

**Нормальна форма:** **3НФ (BCNF)**. Усі атрибути атомарні (1НФ), ключ простий (2НФ), транзитивні залежності відсутні (`region` не визначає `max_capacity`, оскільки сервери в одному регіоні `Europe` мають різну місткість: 15000, 12000, 5000). Декомпозиція не потрібна.

---

### 1.2. Таблиця `Player`
**Атрибути:** `Player(player_id [PK], server_id [FK], nickname [UQ], email [UQ], created_at, level, rating)`  
**Кандидатні ключі:** `player_id`, `nickname`, `email`.  
**Мінімальні ФЗ:**
- `player_id → server_id, nickname, email, created_at, level, rating`
- `nickname → player_id`
- `email → player_id`

**Нормальна форма:** **3НФ (BCNF)**. Усі поля атомарні, первинний ключ простий, жоден неключовий атрибут не визначає інший (`level` та `rating` незалежні). Декомпозиція не потрібна.

---

### 1.3. Таблиця `Match`
**Атрибути:** `Match(match_id [PK], server_id [FK], match_date, duration)`  
**Кандидатний ключ:** `match_id`.  
**Мінімальні ФЗ:**
- `match_id → server_id, match_date, duration`

**Нормальна форма:** **3НФ (BCNF)**. Порушень немає, декомпозиція не потрібна.

---

### 1.4. Таблиця `Player_Inventory`
**Атрибути:** `Player_Inventory(player_id [PK, FK], item_id [PK, FK], quantity, item_level, acquired_date)`  
**Кандидатний ключ:** складений `(player_id, item_id)`.  
**Мінімальні ФЗ:**
- `(player_id, item_id) → quantity, item_level, acquired_date`

**Нормальна форма:** **3НФ (BCNF)**. Усі неключові атрибути мають повну функціональну залежність від усього складеного ключа (кількість, рівень екземпляра та дата отримання належать конкретному гравцю для конкретного предмета). Часткові та транзитивні залежності відсутні.

---

### 1.5. Таблиця `Match_Player`
**Атрибути:** `Match_Player(match_id [PK, FK], player_id [PK, FK], result, score, resources_earned, kills, deaths)`  
**Кандидатний ключ:** складений `(match_id, player_id)`.  
**Мінімальні ФЗ:**
- `(match_id, player_id) → result, score, resources_earned, kills, deaths`

**Нормальна форма:** **3НФ (BCNF)**. Кожен неключовий атрибут залежить від обох частин ключа (у межах одного матчу різні гравці мають різні результати — наприклад, `Victory` та `Defeat` у матчі №1). Часткові та транзитивні залежності відсутні.

---

### 1.6. Таблиця `Item` (проблемна таблиця)
**Атрибути:** `Item(item_id [PK], name [UQ], category, characteristics)`  
**Кандидатні ключі:** `item_id`, `name`.  
**Початкові ФЗ:**
- `item_id → name, category, characteristics`
- `name → item_id`

**Нормальна форма:** **Ненормалізована форма (UNF / порушення 1НФ)**.

#### Виявлені порушення та аномалії в `Item`:
Поле `characteristics TEXT` зберігає **неатомарний список різнорідних фактів** через кому. Наприклад:
- `Napoli`: `'Heavy Cruiser, Caliber: 254mm, Speed: 35.5 knots, Exhaust Smoke Generator'`
- `Schlieffen`: `'Battleship, Caliber: 420mm, Secondary Battery Range: 12.5km, Torpedoes'`

У цьому одному текстовому стовпці змішані:
1. Підклас предмета (`Heavy Cruiser`, `Battleship`, `Super Cruiser`, `Special Fleet Commander`, `Crafting Currency`).
2. Повторювана група характеристик у форматі `назва: значення + одиниця виміру`.

**Наслідки (аномалії):**
- **Проблема атомарності та пошуку:** неможливо фільтрувати чи сортувати предмети за окремою характеристикою (наприклад, калібром чи швидкістю) засобами реляційної моделі без парсингу тексту.
- **Аномалія оновлення:** зміна назви характеристики або одиниці виміру (наприклад, `knots` → `kts`) потребує редагування текстових рядків у всіх записах вручну, що створює ризик неузгодженості.
- **Аномалія вставки:** неможливо зареєструвати новий тип характеристики або клас предмета без створення конкретного екземпляра в `Item`.
- **Аномалія видалення:** видалення єдиного предмета певного класу (наприклад, `Commander_X`) знищує інформацію про зв'язок класу `Special Fleet Commander` із категорією `Character`.

### Підсумок аудиту початкової схеми
Оскільки нормальна форма бази даних визначається за **найнижчою нормальною формою** серед усіх її таблиць, початкова схема ЛР №2 знаходиться у **ненормалізованій формі (UNF)** через таблицю `Item`.

---

## 2. Покрокова нормалізація таблиці `Item` (UNF → 1НФ → 2НФ → 3НФ)

### Крок 0. Початковий стан (UNF)
- **`Item`**(`<u>item_id</u>`, `name`, `category`, `characteristics`)

Атрибут `characteristics` містить повторювану групу значень, що порушує вимогу атомарності 1НФ.

---

### Крок 1. Приведення до першої нормальної форми (1НФ)

**Що робимо:** усуваємо повторювану групу та багатозначне поле `characteristics`. Виділяємо клас предмета в окремий атомарний атрибут `class_name`, а кожну окрему характеристику розгортаємо в окремий рядок з атомарними полями `characteristic_name`, `char_value`, `unit`.

Отримуємо проміжне відношення **`Item_1NF`** зі складеним первинним ключем `(item_id, characteristic_name)`:
- **`Item_1NF`**(`<u>item_id</u>`, `<u>characteristic_name</u>`, `item_name`, `class_name`, `category`, `char_value`, `unit`)

**Мінімальний набір ФЗ для `Item_1NF`:**
1. `item_id → item_name, class_name` *(часткова залежність від частини PK)*
2. `item_name → item_id` *(альтернативний детермінант)*
3. `class_name → category` *(транзитивна залежність: `item_id → class_name → category`; залежність `item_id → category` є надлишковою у мінімальному покритті, оскільки виводиться транзитивно)*
4. `characteristic_name → unit` *(часткова залежність від другої частини PK)*
5. `(item_id, characteristic_name) → char_value` *(повна ФЗ від усього складеного PK)*

**Чому `Item_1NF` не знаходиться у 2НФ:**
Таблиця має складений ключ `(item_id, characteristic_name)`, але містить **часткові залежності**:
- `item_name`, `class_name`, `category` залежать лише від `item_id` (дублюються для кожної характеристики того самого корабля).
- `unit` (одиниця виміру: `mm`, `knots`, `km`, `%`) залежить лише від `characteristic_name`, а не від конкретного предмета.

---

### Крок 2. Приведення до другої нормальної форми (2НФ)

**Що робимо:** усуваємо часткові залежності шляхом декомпозиції `Item_1NF` на три таблиці. Для довідника характеристик вводимо сурогатний ключ `characteristic_id`.

Отримуємо таблиці у **2НФ**:
1. **`Item_2NF`**(`<u>item_id</u>`, `name` [UQ], `class_name`, `category`)
   - ФЗ: `item_id → name, class_name`, `name → item_id`, `class_name → category`.
2. **`Characteristic`**(`<u>characteristic_id</u>`, `name` [UQ], `unit`)
   - ФЗ: `characteristic_id → name, unit`, `name → characteristic_id`.
3. **`Item_Characteristic`**(`<u>item_id</u>` [FK], `<u>characteristic_id</u>` [FK], `char_value`)
   - ФЗ: `(item_id, characteristic_id) → char_value`.

**Які аномалії усунуто:** дані предмета більше не дублюються на кожну характеристику, а одиниця виміру зберігається рівно один раз у таблиці `Characteristic`.

**Чому схема ще не в 3НФ:**
Таблиці `Characteristic` та `Item_Characteristic` вже знаходяться у 3НФ, але в **`Item_2NF`** залишилася **транзитивна залежність**:
- `item_id → class_name → category`

Неключовий атрибут `class_name` однозначно визначає неключовий атрибут `category` (наприклад, `Heavy Cruiser` завжди належить до `Ship`, `Special Fleet Commander` — до `Character`). Це зберігає аномалії вставки, оновлення та видалення для зв'язку «клас → категорія».

---

### Крок 3. Приведення до третьої нормальної форми (3НФ)

**Що робимо:** усуваємо транзитивну залежність `item_id → class_name → category`, виносячи пару `(class_name, category)` у окрему таблицю **`Item_Class`** із сурогатним ключем `class_id`, а в таблиці **`Item`** залишаємо зовнішній ключ `class_id`.

Отримуємо фінальний набір таблиць у **3НФ (BCNF)**:
1. **`Item_Class`**(`<u>class_id</u>`, `class_name` [UQ], `category`)
   - ФЗ: `class_id → class_name, category`; `class_name → class_id`.
2. **`Item`**(`<u>item_id</u>`, `name` [UQ], `class_id` [FK → `Item_Class.class_id`])
   - ФЗ: `item_id → name, class_id`; `name → item_id`.
3. **`Characteristic`**(`<u>characteristic_id</u>`, `name` [UQ], `unit`)
   - ФЗ: `characteristic_id → name, unit`; `name → characteristic_id`.
4. **`Item_Characteristic`**(`<u>item_id</u>` [FK → `Item.item_id`], `<u>characteristic_id</u>` [FK → `Characteristic.characteristic_id`], `char_value`)
   - ФЗ: `(item_id, characteristic_id) → char_value`.

**Які аномалії усунуто:**
- Кожен факт зберігається рівно один раз (`class_name → category` у `Item_Class`, `characteristic → unit` у `Characteristic`, значення параметра у `Item_Characteristic`).
- Можна додати новий клас (наприклад, `Destroyer` категорії `Ship`) або характеристику без створення предметів (немає аномалії вставки).
- Перейменування категорії чи одиниці виміру відбувається в одному рядку (немає аномалії оновлення).
- Видалення предмета не знищує довідникові дані про класи та характеристики (немає аномалії видалення).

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