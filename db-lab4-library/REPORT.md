# Лабораторна 4. Аналітика бібліотеки

Брюховецький Євген Вадимович, ІМ-51.

Вхід - незмінені [дані лабораторної 2](https://github.com/zxromxnd/db-intro-course/blob/lab2-library/db-lab2-library/seed.sql). Демонстрація лабораторної 3 завершується ROLLBACK. Аналізуємо вересень і жовтень 2026 року. Усі запити лише читають дані.

| Файл у queries/ | Що обчислює | Контрольний результат |
|---|---|---|
| [A1_summary.sql](queries/A1_summary.sql) | COUNT, SUM, AVG, MIN, MAX фактичної тривалості | 10 видач, 8 повернень, 2 активні; 91 день, середнє 11.375, мінімум 0, максимум 17 |
| [A2_months.sql](queries/A2_months.sql) | GROUP BY місяць видачі | По 5 видач у вересні та жовтні |
| [A3_active_readers.sql](queries/A3_active_readers.sql) | HAVING не менше двох видач за всю історію | Читачі 1, 2, 3: відповідно 4, 2, 2 |
| [A4_edition_popularity.sql](queries/A4_edition_popularity.sql) | Агрегація видання + примірник + видача | Видання 1 має 5 видач, решта по 1 |
| [J1_inner.sql](queries/J1_inner.sql) | INNER JOIN: хто яку книгу отримав | 10 рядків, по одному на видачу |
| [J2_left.sql](queries/J2_left.sql) | LEFT JOIN: усі читачі, включно без видач | 6 рядків; читач 6 має 0 |
| [J3_cross.sql](queries/J3_cross.sql) | CROSS JOIN: читачі x два місяці | 12 рядків, включно нульові місяці |
| [S1_where.sql](queries/S1_where.sql) | Підзапит WHERE NOT EXISTS: ще не видавані примірники | Лише 202 |
| [S2_select.sql](queries/S2_select.sql) | Підзапит у SELECT: кількість примірників кожного видання | 2, 2, 1, 1, 1, 1 |
| [S3_having.sql](queries/S3_having.sql) | Підзапит HAVING: читачі вище середньої кількості видач | Середнє 10/6; читачі 1, 2, 3 |

Завдання покрито десятьма окремими запитами: 4 агрегатні, 3 з різними типами JOIN (INNER, LEFT, CROSS), 3 з підзапитами. COUNT(NULL) не рахує відсутню видачу після LEFT JOIN. AVG тривалості не включає активні видачі, адже дата повернення ще невідома. Групування за reader_id не зливає двох людей з однаковими іменами. Авторство не приєднується до підрахунку видач, тому співавтори не подвоюють статистику.

## Перевірка

[verify.cjs](verify.cjs) запускає всі 10 файлів і порівнює результати з ручним розрахунком за seed. [Фактичний вивід](results/queries.txt) отримано у PostgreSQL 17.5. Перевіряється зміст рядків, а не лише відсутність помилки SQL.

```powershell
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab4-library/verify.cjs
```

Кожен .sql можна окремо виконати у pgAdmin. [Вимоги курсу](https://github.com/ZheniaTrochun/db-intro-course/blob/fcbed425a9f1470751ce84dd850e9a7b230f24ee/labs/4%20-%20OLAP/lab_4.md).

## Підготовка окремої гілки PR

Цей PR містить лише файли лабораторної 4. Залежності попередніх робіт отримати з їхніх гілок. Команди виконати з кореня власної локальної копії репозиторію перед наведеним вище запуском. Вони додають файли лише до робочої папки, без коміту.

```powershell
git fetch https://github.com/zxromxnd/db-intro-course.git lab2-library
git restore --source=FETCH_HEAD --worktree -- db-lab2-library
npm ci --prefix db-lab2-library
```

Для нової порожньої бази спочатку задати DATABASE_URL і завантажити схему та дані:

```powershell
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab2-library/run.cjs db-lab2-library/schema.sql db-lab2-library/seed.sql
```

Потім виконати команди перевірки цієї лабораторної. Схему й seed повторно в заповнену базу не завантажувати.
