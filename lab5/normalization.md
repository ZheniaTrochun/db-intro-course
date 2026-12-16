# Лабораторна робота 5: нормалізація бази даних

**Тема:** система керування комп'ютерним клубом «NeoPlay»
**Виконали:** Пугач Владислав Олексійович, Пиріг Дмитро Генадійович
**Група:** ІМ-53

## Файли та порядок запуску

- `01_schema_3nf.sql`: видаляє всі таблиці й створює нову схему (3НФ).
- `02_data_3nf.sql`: тестові дані для нової схеми.
- `03_check_3nf.sql`: перевірка схеми та запити.
- `migration_from_lab2.sql`: команди `ALTER TABLE`, які перетворюють базу з лабораторної 2 на нову схему разом з даними.
- `er_3nf.png`: оновлена ER-діаграма.

Нову схему можна отримати двома способами:

1. **З нуля:** `01_schema_3nf.sql`, потім `02_data_3nf.sql`, потім `03_check_3nf.sql`.
2. **З бази лабораторної 2:** спочатку `lab2/01_schema.sql` і `lab2/02_data.sql`, потім `migration_from_lab2.sql`, потім `03_check_3nf.sql`.

Обидва способи дають однакову базу. Запити з лабораторних 3-4, які не використовують змінені стовпці, працюють без змін. Змінені запити наведено у `03_check_3nf.sql`.

## 1. Початкова схема (лабораторна 2)

Первинні ключі (PK) виділено жирним:

- `zone`(zone_id **PK**, name, description)
- `client`(client_id **PK**, full_name, phone, email, birth_date, registered_at)
- `game`(game_id **PK**, title, genre, age_rating)
- `product`(product_id **PK**, name, category, price, stock_quantity)
- `computer`(computer_id **PK**, zone_id FK, inventory_number, cpu, gpu, ram_gb, status)
- `tariff`(tariff_id **PK**, zone_id FK, name, price_per_hour, is_active)
- `gaming_session`(session_id **PK**, client_id FK, computer_id FK, tariff_id FK, started_at, ended_at, hourly_price_at_start)
- `computer_game`(computer_id **PK**, FK, game_id **PK**, FK, installed_at, version)
- `session_product`(session_id **PK**, FK, product_id **PK**, FK, quantity, price_at_sale)

## 2. Функціональні залежності початкової схеми

Залежності визначаємо за правилами клубу, а не за тестовими даними.

**zone**
- `zone_id → name, description`
- `name → zone_id, description` (назва унікальна)

**client**
- `client_id → full_name, phone, email, birth_date, registered_at`
- `phone → client_id` (телефон унікальний), `email → client_id` (email унікальний)

**game**
- `game_id → title, genre, age_rating`
- `title → game_id` (назва унікальна)

**product**
- `product_id → name, category, price, stock_quantity`
- `name → product_id` (назва унікальна)

**computer**
- `computer_id → zone_id, inventory_number, cpu, gpu, ram_gb, status`
- `inventory_number → computer_id` (номер унікальний)
- `zone_id → cpu, gpu, ram_gb` (**уточнення вимог:** усі комп'ютери однієї зони мають однакову конфігурацію, їх купують партіями)

**tariff**
- `tariff_id → zone_id, name, price_per_hour, is_active`
- `(zone_id, name) → tariff_id` (назва тарифу унікальна в зоні)

**gaming_session**
- `session_id → client_id, computer_id, tariff_id, started_at, ended_at, hourly_price_at_start`
- `(computer_id, started_at) → session_id` (на комп'ютері в один момент почати можна лише один сеанс)

**computer_game**
- `(computer_id, game_id) → installed_at, version`

**session_product**
- `(session_id, product_id) → quantity, price_at_sale`

**Чого немає серед залежностей.** У тестових даних випадково збігаються деякі значення: версія гри на всіх комп'ютерах однакова, ціна в покупці дорівнює ціні товару, `hourly_price_at_start` дорівнює ціні тарифу. Але залежностями це не є. Нову версію гри ставлять на комп'ютери поступово, а ціни змінюються з часом, тому ці значення навмисно фіксуються на момент події (`version`, `price_at_sale`, `hourly_price_at_start`). Так само немає залежності `genre → age_rating`: у одному жанрі бувають ігри з різним віковим обмеженням.

## 3. Надлишковість та аномалії

**Таблиця `computer`.** Для кожного комп'ютера окремо записано `cpu`, `gpu`, `ram_gb`, хоча вони визначаються зоною:
- **Надлишковість:** конфігурація Standard повторюється в трьох рядках (PC-01, PC-02, PC-03), VIP у двох.
- **Аномалія оновлення:** щоб замінити відеокарту у всій зоні VIP, треба змінити кожен рядок. Якщо один пропустити, дані суперечитимуть одне одному.
- **Аномалія вставки:** не можна записати конфігурацію нової зони, поки в ній немає жодного комп'ютера.
- **Аномалія видалення:** якщо видалити останній комп'ютер зони, ми втратимо відомості про її конфігурацію.

**Таблиця `client`.** Прізвище, ім'я та по батькові лежать в одному полі `full_name`. Через це не можна нормально шукати чи сортувати за прізвищем, а потрібну частину (наприклад, лише прізвище) доводиться вирізати зі строки.

**Таблиці `game` і `product`.** Жанр і категорія записані текстом у кожному рядку. Якщо перейменувати категорію, треба змінити всі товари, або в базі з'являться дві написання однієї категорії. Це дрібна проблема й формально нормальної форми не порушує (з категорії нічого не випливає). Див. розділ 7.

## 4. Нормальна форма початкової схеми

- **client:** не в 1НФ, бо `full_name` складений атрибут (прізвище, ім'я, по батькові).
- **computer:** у 1НФ і 2НФ (ключ простий, часткових залежностей бути не може), але **не в 3НФ**: є транзитивна залежність `computer_id → zone_id → cpu, gpu, ram_gb`. Неключові атрибути cpu, gpu, ram_gb залежать від іншого неключового атрибута zone_id.
- **computer_game, session_product:** складений ключ, але неключові атрибути залежать від усього ключа, часткових залежностей немає. Таблиці в 2НФ і 3НФ.
- **zone, game, product, tariff, gaming_session:** кожна залежність виходить з ключа (потенційного), тому таблиці в 3НФ (і навіть у BCNF).

**Висновок.** Через `client.full_name` початкова схема не відповідає навіть 1НФ. Якби не цей атрибут, найвищою нормальною формою схеми була б 2НФ, бо `computer` порушує 3НФ.

## 5. Нормалізація крок за кроком

### 5.1. Перехід до 1НФ

Порушення: `client.full_name` складений. Розділяємо його на три атомарні атрибути.

**Було:** `client`(client_id **PK**, full_name, phone, email, birth_date, registered_at)

**Стало:** `client`(client_id **PK**, last_name, first_name, middle_name, phone, email, birth_date, registered_at)

```sql
ALTER TABLE client ADD COLUMN last_name VARCHAR(50);
ALTER TABLE client ADD COLUMN first_name VARCHAR(50);
ALTER TABLE client ADD COLUMN middle_name VARCHAR(50);

UPDATE client
SET last_name   = split_part(full_name, ' ', 1),
    first_name  = split_part(full_name, ' ', 2),
    middle_name = NULLIF(split_part(full_name, ' ', 3), '');

ALTER TABLE client ALTER COLUMN last_name SET NOT NULL;
ALTER TABLE client ALTER COLUMN first_name SET NOT NULL;
ALTER TABLE client DROP COLUMN full_name;
```

`middle_name` може бути порожнім, бо не в усіх людей є по батькові. Решта таблиць без змін. Після цього кроку всі таблиці в 1НФ.

**Схема після 1НФ:**
- `zone`(zone_id **PK**, name, description)
- `client`(client_id **PK**, last_name, first_name, middle_name, phone, email, birth_date, registered_at)
- `game`(game_id **PK**, title, genre, age_rating)
- `product`(product_id **PK**, name, category, price, stock_quantity)
- `computer`(computer_id **PK**, zone_id FK, inventory_number, cpu, gpu, ram_gb, status)
- `tariff`(tariff_id **PK**, zone_id FK, name, price_per_hour, is_active)
- `gaming_session`(session_id **PK**, client_id FK, computer_id FK, tariff_id FK, started_at, ended_at, hourly_price_at_start)
- `computer_game`(computer_id **PK**, FK, game_id **PK**, FK, installed_at, version)
- `session_product`(session_id **PK**, FK, product_id **PK**, FK, quantity, price_at_sale)

### 5.2. Перехід до 2НФ

Складений ключ мають лише `computer_game` (computer_id, game_id) і `session_product` (session_id, product_id). Перевіряємо, чи залежить хоч один неключовий атрибут від частини ключа:

- `installed_at` і `version` залежать від пари «комп'ютер + гра». Одну й ту саму гру встановлюють на різні комп'ютери в різний час і в різних версіях.
- `quantity` і `price_at_sale` залежать від пари «сеанс + товар». Різні сеанси купують різну кількість того самого товару.

Часткових залежностей немає, тому **змін на цьому кроці немає**. Схема після 2НФ така сама, як після 1НФ (список вище).

### 5.3. Перехід до 3НФ

Порушення: у `computer` транзитивна залежність `computer_id → zone_id → cpu, gpu, ram_gb`. Переносимо cpu, gpu, ram_gb в таблицю `zone`, ключ якої `zone_id` і є тим, що їх визначає.

**Було:**
- `zone`(zone_id **PK**, name, description)
- `computer`(computer_id **PK**, zone_id FK, inventory_number, cpu, gpu, ram_gb, status)

**Стало:**
- `zone`(zone_id **PK**, name, description, cpu, gpu, ram_gb)
- `computer`(computer_id **PK**, zone_id FK, inventory_number, status)

```sql
ALTER TABLE zone ADD COLUMN cpu VARCHAR(50);
ALTER TABLE zone ADD COLUMN gpu VARCHAR(50);
ALTER TABLE zone ADD COLUMN ram_gb INTEGER;

UPDATE zone
SET cpu = c.cpu, gpu = c.gpu, ram_gb = c.ram_gb
FROM (SELECT DISTINCT zone_id, cpu, gpu, ram_gb FROM computer) c
WHERE c.zone_id = zone.zone_id;

ALTER TABLE zone ALTER COLUMN cpu SET NOT NULL;
ALTER TABLE zone ALTER COLUMN gpu SET NOT NULL;
ALTER TABLE zone ALTER COLUMN ram_gb SET NOT NULL;
ALTER TABLE zone ADD CONSTRAINT chk_zone_ram CHECK (ram_gb > 0);

ALTER TABLE computer DROP COLUMN cpu;
ALTER TABLE computer DROP COLUMN gpu;
ALTER TABLE computer DROP COLUMN ram_gb;
```

Розбиття без втрат: `computer JOIN zone` повертає усі колишні стовпці старої таблиці `computer`, а залежності збережені. Аномалії зникли: конфігурація зберігається один раз, її можна змінити одним `UPDATE`, вона існує незалежно від наявності комп'ютерів.

## 6. Підсумкова схема (3НФ)

- `zone`(zone_id **PK**, name UNIQUE, description, cpu, gpu, ram_gb)
- `client`(client_id **PK**, last_name, first_name, middle_name, phone UNIQUE, email UNIQUE, birth_date, registered_at)
- `game`(game_id **PK**, title UNIQUE, genre, age_rating)
- `product`(product_id **PK**, name UNIQUE, category, price, stock_quantity)
- `computer`(computer_id **PK**, zone_id FK → zone, inventory_number UNIQUE, status)
- `tariff`(tariff_id **PK**, zone_id FK → zone, name, price_per_hour, is_active; UNIQUE (zone_id, name))
- `gaming_session`(session_id **PK**, client_id FK → client, computer_id FK → computer, tariff_id FK → tariff, started_at, ended_at, hourly_price_at_start)
- `computer_game`(computer_id **PK**, FK → computer, game_id **PK**, FK → game, installed_at, version)
- `session_product`(session_id **PK**, FK → gaming_session, product_id **PK**, FK → product, quantity, price_at_sale)

Повні команди `CREATE TABLE` з типами, ключами й обмеженнями є у файлі `01_schema_3nf.sql`.

### Оновлена ER-діаграма

![ER-діаграма після нормалізації](er_3nf.png)

## 7. Що не нормалізували і чому

- **Ціни в `gaming_session` і `session_product`.** `hourly_price_at_start` і `price_at_sale` виглядають як копія цін з `tariff` і `product`, але це історія: ціна на момент події. Якби брати ціну з таблиці тарифів, після її зміни всі старі сеанси перерахувались би неправильно. Тому це не порушення нормальної форми, а потрібний атрибут.
- **`game.genre` і `product.category`.** З жанру чи категорії нічого не випливає, тому нормальна форма не порушена. Окремі довідники додали б JOIN у кожен запит заради невеликої користі, тому залишили текстом. За потреби їх можна винести пізніше (лабораторна 6).
- **Зона через комп'ютер і тариф.** Сеанс прив'язаний до зони двома шляхами. Правило «тариф з тієї ж зони, що й комп'ютер» залежністю не є, тому його, як і раніше, перевіряє запит або тригер, а не нормалізація.

Зупинилися на 3НФ: вона прибирає виявлені аномалії, а подальше розбиття (наприклад, окрема таблиця для кожного атрибута) лише ускладнило б запити.

## 8. Перевірка після змін

Файл `03_check_3nf.sql` показує:

1. Кількість рядків у таблицях та сама, що й до нормалізації: 3, 5, 5, 5, 6, 6, 7, 9, 6.
2. ПІБ збирається назад з трьох частин, наприклад «Коваленко Андрій Петрович».
3. `computer JOIN zone` повертає комп'ютери з конфігурацією, як у старій таблиці.
4. Запити з лабораторних 3-4 дають ті самі результати: виручка по зонах (Standard 440.00, VIP 300.00, Bootcamp 240.00), витрати клієнтів на товари (Коваленко 175, Ткаченко 60, Шевченко 55, Мельник 35), вільні комп'ютери (PC-01, PC-04, PC-06). Змінилися лише запити, що використовували `full_name`, `cpu`, `gpu` чи `ram_gb`.
5. Обмеження працюють: вставка зони з `ram_gb = 0`, зони без процесора, клієнта без імені, комп'ютера в неіснуючій зоні та неправильного статусу закінчується помилкою (запити закоментовано в кінці файлу).

## 9. Припущення

- Усі комп'ютери однієї зони мають однакову конфігурацію (це уточнення до вимог з лабораторної 1). Якщо в клубі захочуть модернізувати окремий комп'ютер, конфігурацію доведеться повернути в `computer` або винести в окрему таблицю конфігурацій.
- У ПІБ клієнта три частини, розділені пробілами. Переносити існуючі дані з таким форматом можна командою з розділу 5.1.
- Скрипти лабораторних 3-4 написано для схеми лабораторної 2. Після переходу на нову схему їх треба запускати зі змінами, наведеними в `03_check_3nf.sql`.

## 10. Хто що робив

- **Пугач Владислав Олексійович:** `normalization.md`, `er_3nf.png`, `migration_from_lab2.sql`.
- **Пиріг Дмитро Генадійович:** `01_schema_3nf.sql`, `02_data_3nf.sql`, `03_check_3nf.sql`.
