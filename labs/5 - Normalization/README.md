## Стара версія структур таблиць

- **Власник** (`PROPERTY_OWNER`):
  - `INT` | `owner_id` (ID власника) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(100)` | `full_name` (ПІБ) | `NOT NULL`, `UNIQUE`
  - `VARCHAR(20)` | `phone_number` (номер телефону) | `NOT NULL`, `UNIQUE`
  - `VARCHAR(20)` | `passport_data` (паспортні дані) | `NOT NULL`, `UNIQUE`

- **Об'єкт нерухомості** (`PROPERTY`):
  - `INT` | `property_id` (ID об'єкта) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `INT` | `owner_id` (ID власника) | `FK` (`PROPERTY_OWNER.owner_id`), `NOT NULL`
  - `VARCHAR(80)` | `adress` (адреса) | `NOT NULL`, `UNIQUE`

- **Орендар** (`TENANT`):
  - `INT` | `tenant_id` (ID орендаря) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(100)` | `full_name` (ПІБ) | `NOT NULL`
  - `VARCHAR(20)` | `phone_number` (номер телефону) | `NOT NULL`, `UNIQUE`

- **Рієлтор** (`REALTOR`):
  - `INT` | `realtor_id` (ID рієлтора) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(100)` | `full_name` (ПІБ) | `NOT NULL`
  - `VARCHAR(20)` | `phone_number` (номер телефону) | `NOT NULL`, `UNIQUE`
  - `DECIMAL(4, 2)` | `commission_rate` (відсоток комісійних) | `NOT NULL`, `CHECK (commission_rate >= 0)`

- **Заявка** (`APPLICATION`):
  - `INT` | `application_id` (ID заявки) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `INT` | `tenant_id` (ID орендаря) | `FK` (`TENANT.tenant_id`), `NOT NULL`
  - `INT` | `property_id` (ID об'єкта) | `FK` (`PROPERTY.property_id`), `NOT NULL`
  - `DATE` | `submission_date` (дата подачі) | `NOT NULL`
  - `VARCHAR(20)` | `status` (статус) | `NOT NULL`, `CHECK (status IN ('в обробці', 'схвалено', 'відхилено'))`

- **Угода оренди** (`LEASE_AGREEMENT`):
  - `INT` | `lease_id` (ID угоди) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `INT` | `property_id` (ID об'єкта) | `FK` (`PROPERTY.property_id`), `NOT NULL`
  - `INT` | `tenant_id` (ID орендаря) | `FK` (`TENANT.tenant_id`), `NOT NULL`
  - `INT` | `realtor_id` (ID рієлтора) | `FK` (`REALTOR.realtor_id`), `NULLABLE`
  - `DATE` | `start_date` (дата початку) | `NOT NULL`
  - `DATE` | `end_date` (дата закінчення) | `NOT NULL`, `CHECK (end_date > start_date)`
  - `DECIMAL(12, 2)` | `rental_amount` (сума оренди) | `NOT NULL`, `CHECK (rental_amount > 0)`
  - `DECIMAL(12, 2)` | `agency_commission` (комісія агентства) | `NULLABLE`, `CHECK (agency_commission >= 0)`
  - _Обмеження рівня таблиці (`ch_ex_rieltor`):_ `CHECK ((realtor_id IS NOT NULL AND agency_commission IS NOT NULL) OR (realtor_id IS NULL AND agency_commission IS NULL))` — комісія вказується лише за наявності рієлтора.

## ER- діаграма старої бд

![alt text](image.png)

- ## 1NF:

- `property` — виконано після розбиття `adress` на `city_id`, `street`, `building_number`, `apartment_number` (кожен атрибут містить одне атомарне значення).
- `property_owner` — виконано після розбиття `full_name` на `last_name`, `first_name`, `middle_name`.
- `tenant` — виконано після розбиття `full_name` на `last_name`, `first_name`, `middle_name`.
- `realtor` — виконано після розбиття `full_name` на `last_name`, `first_name`, `middle_name`.
- `application` — виконано (усі атрибути атомарні, повторюваних груп немає).
- `lease_agreement` — виконано (усі атрибути атомарні, повторюваних груп немає).
- `city`, `application_status` — виконано.

- ## 2NF:

  Усі таблиці перебувають у **1NF** і мають **прості первинні ключі** (`*_id`), тому часткові функціональні залежності від частини складеного ключа відсутні для всіх таблиць (`property`, `property_owner`, `tenant`, `realtor`, `application`, `lease_agreement`, `city`, `application_status`).

- ## 3NF:
  - `property` — **вимоги порушено** (до винесення міста в довідник):
    - Після розбиття рядка адреси на окремі стовпці (`city`, `street`, `building_number`, `apartment_number`) назва міста (`city`) повторюється в різних об'єктах нерухомості. Якщо додатково враховувати залежність поштового індексу чи району від міста/вулиці, виникає транзитивна залежність (`property_id -> city -> ...`), а без окремого довідника `city` виникає дублювання назв міст та аномалія оновлення при перейменуванні населеного пункту.

- `property_owner` — **вимоги виконані**;
- `tenant` — **вимоги виконані** ;
- `realtor` — **вимоги виконані** ;

- `lease_agreement` — **вимоги порушено**:
  - Неключовий атрибут `agency_commission` залежить від інших неключових атрибутів — `rental_amount` та `realtor_id` (через `commission_rate` у таблиці `realtor`), тобто виникає транзитивна/обчислювана залежність від `lease_id`.
  - Якщо договір завжди укладається на підставі схваленої заявки (`application`), пара `(tenant_id, property_id)` дублюється між `application` та `lease_agreement`

- `application` — **вимоги порушено** (до створення довідника статусів):
  - Текстовий атрибут `status` (`'в обробці'`, `'схвалено'`, `'відхилено'`) повторюється в кожному рядку та є дескриптором, винесення якого в довідник `application_status(status_id, status_name)` із заміною на зовнішній ключ `status_id` усуває дублювання текстових значень і аномалії при зміні назви статусу.

- ## Виправлення:
  - `property`:
    1. Розбити `adress` на атомарні стовпці: `city`, `street`, `building_number`, `apartment_number` (1NF);
    2. Винести назви міст у довідник `city(city_id, city_name)` і замінити текстове поле на зовнішній ключ `city_id` (3NF).
- `property_owner`:
  1. Розбити `full_name` на `last_name`, `first_name`, `middle_name` (1NF);
  2. Інших змін не потребує (2NF і 3NF виконані).
- `tenant`:
  1. Розбити `full_name` на `last_name`, `first_name`, `middle_name` (1NF);
  2. Інших змін не потребує (2NF і 3NF виконані).
- `realtor`:
  1. Розбити `full_name` на `last_name`, `first_name`, `middle_name` (1NF);
  2. Інших змін не потребує (2NF і 3NF виконані).
- `lease_agreement`:
  1. Прибрати надлишковий стовпець `agency_commission`, обчислюючи комісію динамічно у представленні `v_lease_details` за формулою `rental_amount * commission_rate / 100` (3NF);
  2. За потреби бізнес-логіки замінити дубльовану пару `(tenant_id, property_id)` посиланням на `application_id`.
- `application`:
  1. Винести статуси в довідник `application_status(status_id, status_name)` та замінити стовпець `status` на зовнішній ключ `status_id` (3NF);
  2. Перейменувати таблицю в `new_application` після міграції даних.

## Оновлена версія структур таблиць

- **Місто** (`city`):
  - `INT` | `city_id` (ID міста) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(50)` | `city_name` (назва міста) | `NOT NULL`, `UNIQUE`

- **Власник нерухомості** (`property_owner`):
  - `INT` | `owner_id` (ID власника) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(40)` | `last_name` (прізвище) | `NOT NULL`
  - `VARCHAR(40)` | `first_name` (ім'я) | `NOT NULL`
  - `VARCHAR(40)` | `middle_name` (по батькові) | `NOT NULL`
  - `VARCHAR(20)` | `phone_number` (номер телефону) | `NOT NULL`, `UNIQUE`
  - `VARCHAR(20)` | `passport_data` (паспортні дані) | `NOT NULL`, `UNIQUE`
  - _Обмеження рівня таблиці:_ `UNIQUE (last_name, first_name, middle_name)` — заборона повних дублікатів ПІБ.

- **Об'єкт нерухомості** (`property`):
  - `INT` | `property_id` (ID об'єкта) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `INT` | `owner_id` (ID власника) | `FK` (`property_owner.owner_id`), `NOT NULL`
  - `INT` | `city_id` (ID міста) | `FK` (`city.city_id`), `NOT NULL`
  - `VARCHAR(80)` | `street` (вулиця) | `NOT NULL`
  - `VARCHAR(15)` | `building_number` (номер будинку) | `NOT NULL`
  - `VARCHAR(15)` | `apartment_number` (номер квартири) | `NULLABLE`
  - _Обмеження рівня таблиці:_ `UNIQUE (city_id, street, building_number, apartment_number)` — унікальність повної адреси об'єкта.

- **Орендар** (`tenant`):
  - `INT` | `tenant_id` (ID орендаря) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(40)` | `last_name` (прізвище) | `NOT NULL`
  - `VARCHAR(40)` | `first_name` (ім'я) | `NOT NULL`
  - `VARCHAR(40)` | `middle_name` (по батькові) | `NOT NULL`
  - `VARCHAR(20)` | `phone_number` (номер телефону) | `NOT NULL`, `UNIQUE`
  - _Обмеження рівня таблиці:_ `UNIQUE (last_name, first_name, middle_name)` — заборона повних дублікатів ПІБ.

- **Рієлтор** (`realtor`):
  - `INT` | `realtor_id` (ID рієлтора) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(40)` | `last_name` (прізвище) | `NOT NULL`
  - `VARCHAR(40)` | `first_name` (ім'я) | `NOT NULL`
  - `VARCHAR(40)` | `middle_name` (по батькові) | `NOT NULL`
  - `VARCHAR(20)` | `phone_number` (номер телефону) | `NOT NULL`, `UNIQUE`
  - `DECIMAL(4, 2)` | `commission_rate` (відсоток комісійних) | `NOT NULL`, `CHECK (commission_rate >= 0)`
  - _Обмеження рівня таблиці:_ `UNIQUE (last_name, first_name, middle_name)` — заборона повних дублікатів ПІБ.

- **Довідник статусів заявок** (`application_status`):
  - `INT` | `status_id` (ID статусу) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `VARCHAR(20)` | `status_name` (назва статусу) | `NOT NULL`, `UNIQUE`

- **Заявка на оренду** (`application`):
  - `INT` | `application_id` (ID заявки) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `INT` | `tenant_id` (ID орендаря) | `FK` (`tenant.tenant_id`), `NOT NULL`
  - `INT` | `property_id` (ID об'єкта) | `FK` (`property.property_id`), `NOT NULL`
  - `DATE` | `submission_date` (дата подачі) | `NOT NULL`
  - `INT` | `status_id` (ID статусу) | `FK` (`application_status.status_id`), `NOT NULL`

- **Договір оренди** (`lease_agreement`):
  - `INT` | `lease_id` (ID договору) | `PK`, `GENERATED ALWAYS AS IDENTITY`
  - `INT` | `property_id` (ID об'єкта) | `FK` (`property.property_id`), `NOT NULL`
  - `INT` | `tenant_id` (ID орендаря) | `FK` (`tenant.tenant_id`), `NOT NULL`
  - `INT` | `realtor_id` (ID рієлтора) | `FK` (`realtor.realtor_id`), `NULLABLE`
  - `DATE` | `start_date` (дата початку) | `NOT NULL`
  - `DATE` | `end_date` (дата закінчення) | `NOT NULL`, `CHECK (end_date > start_date)`
  - `DECIMAL(12, 2)` | `rental_amount` (сума оренди) | `NOT NULL`, `CHECK (rental_amount > 0)`

## ER- діаграма нової бд

![alt text](<new ER-diagram.png>)
