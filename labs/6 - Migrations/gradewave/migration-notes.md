# Лабораторна робота №6: міграції схеми з Prisma

Gradewave: електронний журнал навчальних груп. Для заповнення й перевірки бази використав скрипти на TypeScript (Node.js 24).

На окремій базі PostgreSQL 18.7 відтворив схему лабораторної №5. Через `npm run seed` запустив [`prisma/seed.ts`](prisma/seed.ts) з клієнтом початкової схеми. На той момент у базі було 8 таблиць, а `grades.feedback` ще зберігав коментарі.

```text
Оцінок: 5; коментарів: 3.
```

Після `prisma db pull` зберіг 8 початкових моделей у [`prisma/baseline.prisma`](prisma/baseline.prisma). У [`0_lab5_baseline`](prisma/migrations/0_lab5_baseline/migration.sql) залишив DDL лаби №5. Оскільки таблиці вже існували, позначив цю міграцію як застосовану через `prisma migrate resolve --applied 0_lab5_baseline`.

Кожну з трьох наступних змін застосував окремим запуском `prisma migrate deploy`. Під час перенесення в базу не писали інші процеси. Для підключення задав `DATABASE_URL` за зразком у [`.env.example`](.env.example).

## 1. Таблиця коментарів

[Перша міграція](prisma/migrations/1_add_grade_feedback/migration.sql) додає `grade_feedback`, щоб до оцінки можна було записати кілька коментарів. Кожен коментар посилається на оцінку за ключем `(enrollment_id, assessment_id)`.

```sql
CREATE TABLE grade_feedback (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id bigint NOT NULL,
    assessment_id bigint NOT NULL,
    body text NOT NULL CHECK (btrim(body) <> ''),
    created_at timestamptz DEFAULT current_timestamp,
    FOREIGN KEY (enrollment_id, assessment_id) REFERENCES grades ON DELETE RESTRICT ON UPDATE RESTRICT
);
```

Скопіював текст із `feedback` як є. Умова з `btrim` у `WHERE` відсіює порожні рядки й ті, що складаються лише з пробілів. Старе поле поки залишив. Початкових дат у базі не було, тому перенесені коментарі отримали `NULL` у `created_at`.

```sql
INSERT INTO grade_feedback (enrollment_id, assessment_id, body, created_at)
SELECT enrollment_id, assessment_id, feedback, NULL
FROM grades
WHERE btrim(feedback) <> '';
```

| ID зарахування | ID роботи | Коментар після перенесення | `created_at` |
| ---: | ---: | --- | --- |
| 1 | 1 | Тестовий коментар 1 | `NULL` |
| 1 | 2 | Тестовий коментар 3 | `NULL` |
| 2 | 1 | Тестовий коментар 2 | `NULL` |

На окремій копії перевірив два випадки: текст із пробілами на початку й у кінці скопіювався дослівно, а рядок із самих пробілів не створив коментаря.

## 2. Перейменування максимального бала

У [другій міграції](prisma/migrations/2_rename_max_points/migration.sql) перейменував `assessments.max_score` на `max_points`. `RENAME COLUMN` зберіг значення, тип `numeric(6,2)` і обмеження діапазону.

```sql
ALTER TABLE assessments RENAME COLUMN max_score TO max_points;
```

У роботах з ID від `1` до `5` значення до й після збіглися: `20.00`, `30.00`, `10.00`, `15.00`, `20.00`. Спробував поставити `max_points` у `0` й отримав помилку `23514`. У моделі `assessments` поле тепер записане як `max_points Decimal @db.Decimal(6, 2)`.

## 3. Видалення `grades.feedback`

[Третя міграція](prisma/migrations/3_remove_legacy_feedback/migration.sql) спочатку блокує запис. Для кожного непорожнього старого коментаря вона шукає рядок із тим самим ключем оцінки, тим самим текстом і `created_at IS NULL`. Якщо всі збіги знайдено, той самий `DO`-блок виконує:

```sql
ALTER TABLE grades DROP COLUMN feedback;
```

Після міграції з моделі `grades` зникло поле `feedback String?`. Коментарі тепер читаю через `grade_feedback grade_feedback[]`. У базі залишилися всі 5 оцінок і 3 перенесені коментарі. Бали, версії й час оновлення оцінок збіглися з початковими.

На окремій копії перед третьою міграцією змінив текст у старому полі. Міграція зупинилася з помилкою:

```text
Error: P3018
Migration name: 3_remove_legacy_feedback
Database error code: P0001
ERROR: Legacy grade feedback did not migrate completely
```

Після помилки перевірив, що `grades.feedback` досі існує, а перенесений коментар лишився без змін. На копії з узгодженими даними міграція пройшла.

## Остаточна схема

Повторив `prisma db pull` і отримав 9 моделей у [`prisma/schema.prisma`](prisma/schema.prisma). `prisma migrate status` показав `Database schema is up to date!`. Порівняв базу з історією міграцій через `prisma migrate diff` і отримав `No difference detected.` Також застосував усю історію на порожній базі. Обмеження `CHECK` залишив у SQL-міграціях, оскільки `db pull` не відображає їх повністю в моделях.

У запитах лабораторної №4 підставив `a.max_points` замість `a.max_score` й отримав ті самі результати в усіх 11 запитах.

## Вставлення й читання через Prisma Client

Створив обидва клієнти через `npm run generate` і перевірив типи скриптів через `npm run typecheck`. Після міграцій запустив `npm run verify`. У [`src/verify-client.ts`](src/verify-client.ts) виклик `grade_feedback.create` записав новий коментар, а `grades.findUniqueOrThrow` прочитав оцінку з максимальним балом і обома коментарями:

```json
{
  "points": "18.00",
  "max_points": "20.00",
  "inserted_id": "4",
  "comments": [
    {
      "id": "1",
      "body": "Тестовий коментар 1",
      "created_at": null
    },
    {
      "id": "4",
      "body": "Новий коментар через Prisma Client",
      "created_at": "2026-12-18T02:37:53.733Z"
    }
  ]
}
```
