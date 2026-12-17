# Лабораторна робота №5. Нормалізація бази даних (1НФ -> 2НФ -> 3НФ)

Виконавець: Цуркан Артем ІМ-51
 
Предметна область: журнал боїв і втрат військового театру (Hearts of Iron IV, Theater Combat Log).

## 1. Аудит початкової схеми (Лаба 2) та виявлені аномалії

У початковій схемі з 9 таблиць більшість сутностей (`theaters`, `division_templates`, `equipment_types`, `battles`, `battle_template_participation`, `battle_equipment_losses`) вже відповідали 3НФ. Проте в трьох таблицях є реальна надлишковість і порушення нормальних форм.

### `armies` (найвища форма: 0НФ / не в 1НФ)
Стовпець `commander_traits` зберігає перелік рис генерала в одному текстовому рядку через кому (`'Panzer Leader, Trickster, Brilliant Strategist'`). Це порушує атомарність атрибутів (1НФ), через що неможливо коректно шукати генералів за конкретною рисою чи підтримувати цілісність назв рис.

Окрім того, в `armies` містяться дані самого генерала (`commander_name`, `commander_skill`). Це створює транзитивну залежність `army_id -> commander_name -> commander_skill` та три аномалії:
- Аномалія вставки: не можна зберегти генерала в базі, поки йому не призначена армія.
- Аномалія оновлення: якщо генерал змінює навичку або переводиться в іншу армію, доведеться шукати й правити його дані в таблиці армій.
- Аномалія видалення: розформування армії стирає інформацію про самого генерала.

### `provinces` (найвища форма: 2НФ, порушення 3НФ)
Усі атрибути атомарні, первинний ключ простий (`province_id`), тому таблиця перебуває у 2НФ. Але `region_climate` залежить від неключового атрибута `strategic_region`, а не напряму від `province_id` (наприклад, для Києва і Харкова двічі зберігається пара `Ukraine -> temperate`, для Курська і Смоленська `Western Russia -> temperate`). Якщо змінити клімат регіону в одному рядку і забути в іншому, виникне суперечність даних.

### `countries` (дублювання довідника альянсів)
Поле `faction_name` повторює текстові назви альянсів (`Axis`, `Allies`, `Comintern`) у багатьох рядках. Хоча формально при одному текстовому полі це ще не ламає 2НФ, винесення альянсів у довідник `factions` прибирає ризик друкарських помилок і спрощує перейменування фракції в одному місці.

## 2. Функціональні залежності початкової схеми

Мінімальний набір функціональних залежностей (ФЗ) для кожної таблиці Лаби 2:

- `countries`:
  - `country_id -> country_tag, name, ideology, faction_name`
  - `country_tag -> country_id, name, ideology, faction_name`
  - `name -> country_id, country_tag, ideology, faction_name`
- `theaters`:
  - `theater_id -> country_id, name, priority_level`
  - `(country_id, name) -> theater_id, priority_level`
- `armies`:
  - `army_id -> theater_id, name, commander_name, commander_skill, commander_traits`
  - `commander_name -> commander_skill, commander_traits` *(транзитивна залежність + неатомарне поле `commander_traits`)*
- `provinces`:
  - `province_id -> name, terrain_type, strategic_region, supply_hub_present`
  - `strategic_region -> region_climate` *(транзитивна залежність)*
- `division_templates`:
  - `template_id -> country_id, name, role_category, combat_width, manpower_size`
  - `(country_id, name) -> template_id, role_category, combat_width, manpower_size`
- `equipment_types`:
  - `equipment_id -> name, category, production_cost_ic, reliability`
  - `name -> equipment_id, category, production_cost_ic, reliability`
- `battles`:
  - `battle_id -> army_id, province_id, enemy_country_id, started_at, ended_at, combat_role, outcome, friendly_divisions_count, enemy_divisions_count, friendly_manpower_lost, enemy_manpower_lost, air_support_bonus`
- `battle_template_participation`:
  - `(battle_id, template_id) -> divisions_engaged, template_manpower_lost` *(повна залежність від складеного ключа, 2НФ і 3НФ виконані)*
- `battle_equipment_losses`:
  - `loss_id -> battle_id, equipment_id, side, loss_reason, quantity_lost`
  - `(battle_id, equipment_id, side, loss_reason) -> loss_id, quantity_lost`

## 3. Покрокова нормалізація (1НФ -> 2НФ -> 3НФ)

### Крок 1: перехід до 1НФ (усунення повторюваних груп в `armies`)

Щоб прибрати список рис через кому в `armies.commander_traits`, розбиваємо повторювані значення на окремі рядки. На проміжному етапі 1НФ утворюється окрема таблиця зв'язку між армією/командиром і назвою риси:
- `armies_1nf(army_id PK, theater_id FK, name, commander_name, commander_skill)`
- `army_commander_traits_1nf((army_id, trait_name) PK, commander_name)`

Тепер кожна комірка містить рівно одне атомарне значення.

### Крок 2: перехід до 2НФ (усунення часткових залежностей)

У проміжній таблиці `army_commander_traits_1nf` зі складеним ключем `(army_id, trait_name)` поле `commander_name` залежить лише від частини ключа (`army_id`), а не від усієї пари. Прибираємо `commander_name` із таблиці зв'язку й залишаємо в ній тільки складений ключ, а довідник назв рис виносимо в окрему таблицю `traits(trait_id PK, name UQ)`.

У всіх інших таблицях первинні ключі або прості, або (як у `battle_template_participation`) усі неключові атрибути залежать від повного складеного ключа.

### Крок 3: перехід до 3НФ (усунення транзитивних залежностей)

1. Декомпозиція `armies` на `armies`, `commanders`, `traits`, `commander_traits`:
   - `commanders(commander_id PK, country_id FK, full_name UQ, skill_level)`
   - `traits(trait_id PK, name UQ)`
   - `commander_traits(commander_id PK/FK, trait_id PK/FK)`
   - `armies(army_id PK, theater_id FK, commander_id FK, name)`
   Залежність `commander_name -> commander_skill` більше не лежить усередині `armies`. Командира можна створити без армії, перевести в іншу армію або змінити його навичку в одному рядку.
2. Декомпозиція `provinces` на `provinces` і `strategic_regions`:
   - `strategic_regions(region_id PK, name UQ, climate)`
   - `provinces(province_id PK, region_id FK, name, terrain_type, supply_hub_present)`
   Транзитивна залежність `province_id -> strategic_region -> region_climate` повністю зникла.
3. Винесення довідника альянсів `factions` із `countries`:
   - `factions(faction_id PK, name UQ)`
   - `countries(country_id PK, country_tag UQ, name UQ, ideology, faction_id FK)`

## 4. Команди `ALTER TABLE` та SQL-скрипти

Перехід живої бази з Лаби 2 у 3НФ без втрати жодного рядка реалізований у [normalize.sql](./normalize.sql) (створення нових таблиць, перенесення даних через `INSERT ... SELECT` і `unnest(string_to_array(...))`, додавання зовнішніх ключів через `ALTER TABLE ... ADD COLUMN` та видалення застарілих стовпців через `ALTER TABLE ... DROP COLUMN`).

Чистий DDL-скрипт для створення нормалізованої 3НФ-схеми з нуля (14 таблиць) збережений у [schema_3nf.sql](./schema_3nf.sql). Вивід виконання обох скриптів у PostgreSQL 17 зафіксовано в [results/normalization_output.txt](./results/normalization_output.txt).

## 5. Оновлена ER-діаграма (3НФ)

Схема після нормалізації містить 14 таблиць (вихідний Mermaid-код: [diagrams/er-diagram-3nf.mmd](./diagrams/er-diagram-3nf.mmd)).

![ER-діаграма після нормалізації до 3НФ](./diagrams/er-diagram-3nf.png)
