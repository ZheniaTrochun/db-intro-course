## Звіт до лабораторної роботи №5

Виконала: Грищенко Марина Володимирівна, група ІМ-51

### Виконання роботи

Для виконання лабораторної роботи використано базу даних житлового
агентства з ЛР №2. Роботу виконано у PostgreSQL через pgAdmin 4.
SQL-файли підготовлено у Visual Studio Code.

Мета роботи - проаналізувати функціональні залежності, перевірити
нормальні форми таблиць та вдосконалити зберігання адрес нерухомості.

### Аналіз початкової схеми

Початкова база даних містить шість таблиць: property_owner, property,
tenant, realtor, application та lease_agreement.

У таблиці property адреса зберігалася одним текстовим полем adress:

- property_id - первинний ключ (PK);
- owner_id - зовнішній ключ (FK) на таблицю property_owner;
- adress - унікальна адреса об'єкта.

![Початкова таблиця property](results/query_1.png)

Зберігання адреси одним полем ускладнює пошук за містом або вулицею.
Якщо на одній вулиці є кілька об'єктів, її назва повторюється, а при
перейменуванні потрібно оновлювати всі відповідні записи.

### Функціональні залежності початкових таблиць

Функціональна залежність X → Y означає, що X однозначно визначає Y.
Якщо праворуч наведено кілька полів, це окремі залежності для кожного з них.

| Таблиця | Кандидатні ключі | Функціональні залежності | Нормальна форма |
| --- | --- | --- | --- |
| property_owner | owner_id; full_name; phone_number; passport_data | owner_id → full_name, phone_number, passport_data; full_name → owner_id; phone_number → owner_id; passport_data → owner_id | 3НФ (також НФБК) |
| property | property_id; adress | property_id → owner_id, adress; adress → property_id | 3НФ (також НФБК), якщо адреса є атомарним значенням |
| tenant | tenant_id; phone_number | tenant_id → full_name, phone_number; phone_number → tenant_id | 3НФ (також НФБК) |
| realtor | realtor_id; phone_number | realtor_id → full_name, phone_number, commission_rate; phone_number → realtor_id | 3НФ (також НФБК) |
| application | application_id | application_id → tenant_id, property_id, submission_date, status | 3НФ (також НФБК) |
| lease_agreement | lease_id | lease_id → property_id, tenant_id, realtor_id, start_date, end_date, rental_amount, agency_commission | 3НФ (також НФБК) |

Залежності визначено за ключами, обмеженнями UNIQUE та правилами
предметної області. Комісія в договорі є зафіксованим значенням, яке
не обов'язково залежить від поточної ставки рієлтора.

За наведеними залежностями початкова схема відповідає 3НФ, якщо
адресу розглядати як одне значення. Для зручнішої роботи з адресами
вирішено вдосконалити таблицю property.

### Етапи нормалізації

#### Перша нормальна форма (1НФ)

Поля таблиці мають містити окремі значення без повторюваних груп.

Початкова структура:

property(property_id PK, owner_id FK, adress UNIQUE)

Логічний проміжний варіант із розділеною адресою:

property(property_id PK, owner_id FK, city, street_name, building_number, apartment_number)

За умови унікальності повної адреси альтернативним ключем є комбінація
(city, street_name, building_number, apartment_number).

#### Друга нормальна форма (2НФ)

У початковій схемі всі кандидатні ключі складаються з одного поля.
У проміжній структурі власник залежить від конкретного об'єкта, а не
від окремої частини адреси. Часткових залежностей не виявлено,
тому додаткова декомпозиція для 2НФ не потрібна.

#### Третя нормальна форма (3НФ)

Для уникнення повторного зберігання відомостей про вулицю створено
окрему таблицю street.

Кінцева структура:

- street(street_id PK, city, street_name);
- property(property_id PK, owner_id FK, street_id FK, building_number, apartment_number).

Кандидатні ключі street: street_id та (city, street_name).

Кандидатні ключі property: property_id та (street_id, building_number, apartment_number).

Функціональні залежності:

- street_id → city, street_name;
- (city, street_name) → street_id;
- property_id → owner_id, street_id, building_number, apartment_number;
- (street_id, building_number, apartment_number) → property_id.

Детермінантами цих залежностей є кандидатні ключі, тому кінцеві таблиці
відповідають 3НФ (також НФБК). Інші п'ять початкових таблиць залишено
без змін, оскільки порушень 3НФ у них не виявлено. Поділ адреси є
вдосконаленням моделі даних, а не виправленням обов'язкового порушення 3НФ
початкової схеми.

### Зміна структури бази даних

Команди для зміни початкової бази знаходяться у файлі [migration.sql](migration.sql).

1. Створено та заповнено таблицю street з первинним ключем street_id
   та обмеженням UNIQUE для міста й назви вулиці.

   ![Таблиця street](results/query_2.png)

2. До таблиці property додано нові поля:

       ALTER TABLE property
       ADD COLUMN street_id INT,
       ADD COLUMN building_number VARCHAR(10),
       ADD COLUMN apartment_number VARCHAR(10);

3. За допомогою UPDATE перенесено дані з початкової таблиці.

   ![Перенесення даних](results/query_3.png)

4. Через JOIN перевірено відповідність адрес початковим даним.

   ![Результат JOIN](results/query_4.png)

5. Встановлено обмеження та видалено старе поле adress.

       ALTER TABLE property
       ALTER COLUMN street_id SET NOT NULL,
       ALTER COLUMN building_number SET NOT NULL,
       ALTER COLUMN apartment_number SET NOT NULL;

       ALTER TABLE property
       ADD FOREIGN KEY (street_id) REFERENCES street(street_id);

       ALTER TABLE property
       ADD UNIQUE (street_id, building_number, apartment_number);

       ALTER TABLE property
       DROP COLUMN adress;

   ![Кінцева структура property](results/query_5.png)

У цій моделі всі об'єкти є квартирами, тому номер квартири є
обов'язковим полем.

### Кінцева схема бази даних

Повна структура семи таблиць із ключами та початковими даними
знаходиться у файлі [normalized.sql](normalized.sql).

Зв'язки між таблицями:

- property_owner → property;
- street → property;
- property → application;
- tenant → application;
- property → lease_agreement;
- tenant → lease_agreement;
- realtor → lease_agreement.

Це зв'язки один-до-багатьох. Участь рієлтора в договорі необов'язкова.

![ER-діаграма після нормалізації](er_diagram.png)

### Порядок запуску

1. Запустити PostgreSQL та pgAdmin через Docker Compose.
2. Створити порожню базу даних housing_agency_lab5.
3. Виконати початковий файл db.sql з ЛР №2.
4. Виконати [migration.sql](migration.sql).
5. Перевірити таблиці street та property через SELECT і JOIN.

Альтернативно можна виконати [normalized.sql](normalized.sql) в окремій
порожній базі. Попередні SQL-файли при цьому запускати не потрібно.

Скрипт migration.sql розрахований на початкові чотири записи з ЛР №2.

### Результати перевірки

Файл normalized.sql перевірено в окремій базі housing_agency_lab5_test.
Успішно створено всі сім таблиць.

![Перевірка створення таблиць](results/query_6.png)

В основній базі перевірено первинний ключ property_id, зовнішні ключі
owner_id та street_id і унікальність комбінації
street_id, building_number та apartment_number.

![Перевірка обмежень](results/query_7.png)

Усі чотири об'єкти нерухомості збережено. Запит JOIN повернув правильні
адресні дані для кожного об'єкта.

### Висновок

Під час виконання лабораторної роботи я проаналізувала функціональні
залежності та нормальні форми таблиць. Створила таблицю вулиць, перенесла
адресні дані та встановила необхідні обмеження. Перевірила кінцеву схему
у PostgreSQL. Оновлена структура спрощує роботу з адресами та зменшує
можливість дублювання даних про вулиці.
