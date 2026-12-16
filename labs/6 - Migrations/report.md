## Звіт до лабораторної роботи №6

Виконала: Грищенко Марина Володимирівна, група ІМ-51

### Виконання роботи

Для виконання роботи використано нормалізовану базу даних житлового
агентства з ЛР №5. Створено окрему базу housing_agency_lab6.

Мета роботи - навчитися змінювати структуру бази даних за допомогою
міграцій Prisma ORM та перевіряти результат у Prisma Studio.

Використано PostgreSQL, pgAdmin 4, Visual Studio Code, Node.js
та Prisma ORM 6.19.3.

### Підготовка бази даних

Початкову структуру та тестові дані перенесено з ЛР №5 у файл
[initial.sql](initial.sql). Після підключення Prisma до PostgreSQL
виконано команду:

    npx prisma db pull

Отримано сім моделей у файлі [schema.prisma](prisma/schema.prisma).
Prisma вивела попередження щодо підтримки обмежень CHECK.
Ці обмеження залишено в початковому SQL-скрипті.

![Отримання початкової схеми](results/query_1.png)

### Виконання міграцій

Усі файли міграцій знаходяться в папці [prisma/migrations](prisma/migrations).

#### 1. Базова міграція - 0_init

Для вже створеної бази сформовано початкову міграцію на основі initial.sql.
Щоб не створювати наявні таблиці повторно, її позначено як застосовану:

    npx prisma migrate resolve --applied 0_init
    npx prisma migrate status

Після перевірки Prisma повідомила, що незастосованих міграцій немає.

![Базова міграція](results/query_2.png)

#### 2. Додавання таблиці - add_property_viewing

До зміни база містила сім таблиць і не мала окремої таблиці
для переглядів нерухомості.

Після зміни додано модель:

    model property_viewing {
      viewing_id   Int      @id @default(autoincrement())
      property_id  Int
      tenant_id    Int
      viewing_date DateTime @db.Date
      notes        String?  @db.VarChar(200)
      property     property @relation(fields: [property_id], references: [property_id], onDelete: NoAction, onUpdate: NoAction)
      tenant       tenant   @relation(fields: [tenant_id], references: [tenant_id], onDelete: NoAction, onUpdate: NoAction)
    }

У моделях property та tenant додано зворотні зв'язки:

    property_viewing property_viewing[]

Для застосування зміни виконано:

    npx prisma migrate dev --name add_property_viewing

Кількість основних таблиць збільшилася із семи до восьми.

![Додавання таблиці](results/query_3.png)

#### 3. Додавання поля - add_property_availability

До зміни в моделі property не було окремого поля доступності.

Після зміни додано:

    is_available Boolean @default(true)

Поле дозволяє позначати доступність об'єкта нерухомості. Початкове
значення - true; автоматична перевірка договорів оренди не передбачена.

Виконано команду:

    npx prisma migrate dev --name add_property_availability

![Додавання поля](results/query_4.png)

#### 4. Видалення поля - remove_viewing_notes

До зміни модель property_viewing містила необов'язкове поле:

    notes String? @db.VarChar(200)

Після зміни залишилися поля viewing_id, property_id, tenant_id та
viewing_date, а також зв'язки з моделями property і tenant.
Поле notes видалено до внесення тестового запису.

Виконано команду:

    npx prisma migrate dev --name remove_viewing_notes

![Видалення поля](results/query_5.png)

### Перевірка через Prisma Studio

Для перевірки кінцевої структури виконано:

    npx prisma studio

До таблиці property_viewing додано тестовий запис:

- viewing_id - 1;
- property_id - 1;
- tenant_id - 1;
- viewing_date - 2026-12-16.

Запис успішно збережено. Поле notes відсутнє, збережено зв'язки
з нерухомістю та орендарем.

![Тестовий запис](results/query_6.png)

У таблиці property збережено всі чотири початкові записи та додано
поле is_available зі значенням true.

![Перевірка поля доступності](results/query_7.png)

### Порядок запуску

1. Запустити PostgreSQL через Docker Compose з кореня репозиторію.
2. Створити окрему порожню базу housing_agency_lab6 у pgAdmin.
3. Перейти в папку 6 - Migrations та встановити залежності командою:

       npm ci

4. Створити локальний файл .env і вказати DATABASE_URL з параметрами
   підключення до створеної бази PostgreSQL.
5. Застосувати всі збережені міграції:

       npx prisma migrate deploy

6. Перевірити їхній стан та запустити Prisma Studio:

       npx prisma migrate status
       npx prisma studio

Базова міграція вже містить початкову структуру та тестові дані,
тому при запуску на порожній базі initial.sql окремо виконувати
не потрібно. Тестовий запис перегляду можна додати через Prisma Studio
за наведеним прикладом.

### Висновок

Під час виконання лабораторної роботи я підключила Prisma ORM до
PostgreSQL, отримала початкову схему та застосувала міграції.
Створила нову таблицю, додала поле доступності та видалила зайве поле.
Результат перевірила через Prisma Studio. Початкові дані збережено,
а зміни структури зафіксовано у файлах міграцій.
