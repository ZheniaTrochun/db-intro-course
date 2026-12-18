# Лабораторна робота №6

## Мета

У цій роботі я підключив Prisma до бази TaskFlow і змінив її схему трьома міграціями: додав таблицю вкладень, поле для архівування завдань і видалив поле з таблиці проєктів.

## Початкова схема

У ЛР5 база TaskFlow складалася з таких таблиць:

| Таблиця           | Призначення                              |
| ----------------- | ---------------------------------------- |
| `users`           | зберігає користувачів                    |
| `projects`        | зберігає проєкти                         |
| `project_members` | зберігає учасників проєктів та їхні ролі |
| `tasks`           | зберігає завдання проєктів               |
| `comments`        | зберігає коментарі до завдань            |
| `labels`          | зберігає мітки                           |
| `task_labels`     | пов’язує завдання з мітками              |

Я підключив Prisma до бази `taskflow_lab6` і виконав `npx prisma db pull`. Prisma прочитала наявні таблиці та створила відповідні моделі у файлі `prisma/schema.prisma`.

Під час аналізу Prisma попередила про `CHECK`-обмеження в таблицях. Щоб зберегти ці обмеження, початкову міграцію я створив на основі SQL-схеми з ЛР5. Потім позначив її як уже застосовану:

```bash
npx prisma migrate resolve --applied 0_init
```

## Початкова міграція

Початкова схема збережена у `prisma/migrations/0_init/migration.sql`. Вона фіксує структуру бази до внесення змін у цій лабораторній роботі. Команда `npx prisma migrate status` підтвердила, що база синхронізована з історією міграцій.

## Міграція 1. Додавання таблиці вкладень

Я додав таблицю `task_attachments`, щоб зберігати посилання на файли, прикріплені до завдань. У таблиці є первинний ключ `attachment_id`, зовнішній ключ `task_id`, посилання `file_url` і час завантаження `uploaded_at`. Ідентифікатор і час завантаження заповнюються автоматично.

Міграція: `20261213160120_add_task_attachments`

До міграції моделі вкладень не було. Після міграції в `schema.prisma` з’явилася модель:

```prisma
model task_attachments {
  attachment_id Int      @id @default(autoincrement())
  task_id       Int
  file_url      String
  uploaded_at   DateTime @default(now()) @db.Timestamptz(6)

  tasks tasks @relation(fields: [task_id], references: [task_id], onDelete: NoAction, onUpdate: NoAction)
}
```

У моделі `tasks` також з’явилося поле зв’язку:

```prisma
task_attachments task_attachments[]
```

Основна SQL-зміна:

```sql
CREATE TABLE "task_attachments" (
    "attachment_id" SERIAL NOT NULL,
    "task_id" INTEGER NOT NULL,
    "file_url" TEXT NOT NULL,
    "uploaded_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "task_attachments_pkey" PRIMARY KEY ("attachment_id")
);

ALTER TABLE "task_attachments"
ADD CONSTRAINT "task_attachments_task_fk"
FOREIGN KEY ("task_id") REFERENCES "tasks"("task_id")
ON DELETE NO ACTION ON UPDATE NO ACTION;
```

Спочатку я перевірив кількість рядків у новій таблиці: результат був `0`. Потім відкрив `task_attachments` у Prisma Studio та додав вкладення для завдання №1. Запис зберігся, а `attachment_id` і `uploaded_at` заповнилися автоматично.

Скріншоти: [0.png](screenshots/0.png) - таблиця до вставлення запису; [4.png](screenshots/4.png) - запис після вставлення.

## Міграція 2. Додавання поля для архівування

До таблиці `tasks` я додав поле `is_archived` типу `Boolean`. За замовчуванням його значення - `false`.

Міграція: `20261213160924_add_task_is_archived`

До міграції в моделі `tasks` цього поля не було. Після міграції воно з’явилося так:

```prisma
is_archived Boolean @default(false)
```

SQL-зміна:

```sql
ALTER TABLE "tasks"
ADD COLUMN "is_archived" BOOLEAN NOT NULL DEFAULT false;
```

Після застосування міграції я перевірив ідентифікатори, назви завдань і значення `is_archived`. Усі сім завдань залишилися в таблиці, а значення нового поля дорівнює `false`.

Скріншоти: [1.png](screenshots/1.png) - результат SQL-запиту; [5.png](screenshots/5.png) - таблиця `tasks` у Prisma Studio.

## Міграція 3. Видалення опису проєкту

З таблиці `projects` я видалив поле `description`. Перед створенням міграції Prisma попередила, що поле містить дані. Я підтвердив створення міграції, оскільки працював із тестовою базою `taskflow_lab6`.

Міграція: `20261213162113_drop_project_description`

До міграції в моделі `projects` було поле:

```prisma
description String?
```

Після міграції цього поля в моделі більше немає.

SQL-зміна:

```sql
ALTER TABLE "projects"
DROP COLUMN "description";
```

Після застосування міграції я перевірив, що в таблиці залишилися всі три проєкти:

```sql
SELECT project_id, name
FROM projects
ORDER BY project_id;
```

У результаті відобразилися `TaskFlow Web`, `Mobile Client` та `Internal Tools`.

Скріншоти: [2.png](screenshots/2.png) - проєкти з полем `description` до міграції; [3.png](screenshots/3.png) - проєкти після видалення поля.

## Перевірка

Після змін я виконав команди:

```bash
npx prisma format
npx prisma validate
npx prisma migrate status
```

`prisma validate` підтвердила, що схема Prisma коректна. `prisma migrate status` показала, що база синхронізована з міграціями. Також я перевірив нову таблицю та поле `is_archived` через Prisma Studio.

## Порядок відтворення роботи

Для запуску необхідні PostgreSQL, Node.js та npm.

1. Створити окрему тестову базу даних `taskflow_lab6`.
2. Перейти до каталогу `Lab6`.
3. Встановити залежності:

```bash
npm ci
```

4. Створити файл `.env` і вказати параметри підключення
   до PostgreSQL:

```env
DATABASE_URL="postgresql://USER:PASSWORD@localhost:5432/taskflow_lab6"
```

Замість `USER` і `PASSWORD` потрібно вказати власні
дані для підключення, за потреби змінити порт.

5. Застосувати міграції до порожньої бази:

```bash
npx prisma migrate deploy --config prisma7.config.ts
```

6. Перевірити схему та стан міграцій:

```bash
npx prisma validate --config prisma7.config.ts
npx prisma migrate status --config prisma7.config.ts
```

## Порядок застосування міграцій

| Міграція | Призначення |
|---|---|
| `0_init` | Створення початкової схеми з ЛР5 |
| `20261213160120_add_task_attachments` | Додавання таблиці вкладень |
| `20261213160924_add_task_is_archived` | Додавання поля архівування |
| `20261213162113_drop_project_description` | Видалення опису проєкту |

## Очікуваний результат

- Створено 8 таблиць предметної області.
- Таблиця `task_attachments` пов'язана з таблицею `tasks`.
- У таблиці `tasks` є поле `is_archived` зі значенням
  `false` за замовчуванням.
- У таблиці `projects` відсутнє поле `description`.
- Усі міграції застосовано успішно.

Для відтворення перевірок із тестовими даними, наведених
на скріншотах, потрібно спочатку створити початкову схему
за допомогою `normalized_schema.sql` з ЛР5 та заповнити
її через `seed.sql` з ЛР2.

У такому випадку перед застосуванням наступних міграцій
необхідно позначити початкову міграцію як виконану:

```bash
npx prisma migrate resolve --applied 0_init --config prisma7.config.ts
npx prisma migrate deploy --config prisma7.config.ts
```

Цей варіант виконується на окремій базі замість застосування
всіх міграцій до порожньої бази.

## Висновок

У цій лабораторній роботі я підключив Prisma до TaskFlow і застосував три міграції: додав таблицю вкладень, поле `is_archived` та видалив `description` із проєктів. Зміни перевірив у Prisma Studio й SQL-запитами, а стан міграцій - командою `prisma migrate status`.
