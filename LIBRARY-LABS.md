# Бібліотека. Лабораторні з баз даних

Брюховецький Євген Вадимович, ІМ-51. Індивідуальне виконання.

## Послідовність

| Робота | Результат | Точка входу | Локальна гілка |
|---|---|---|---|
| 1 | Вимоги та ER-модель | [REPORT](db-lab1-library/REPORT.md) | lab1-library |
| 2 | PostgreSQL: таблиці, ключі, обмеження, дані | [REPORT](db-lab2-library/REPORT.md) | lab2-library |
| 3 | SELECT, INSERT, UPDATE, DELETE | [REPORT](db-lab3-library/REPORT.md) | lab3-library |
| 4 | Агрегація, JOIN, підзапити | [REPORT](db-lab4-library/REPORT.md) | lab4-library |
| 5 | Функціональні залежності та нормалізація | [normalization](db-lab5-library/normalization.md) | lab5-library |
| 6 | Інтроспекція й три зміни через Prisma | [migration-notes](db-lab6-library/migration-notes.md) | lab6-library |

Гілки послідовні: кожна наступна містить попередні роботи. Для перегляду лише нового кроку порівняти lab2-library з lab1-library, lab3-library з lab2-library тощо. PR до master викладача до злиття попередніх робіт також покаже їхні зміни; це потрібно врахувати при виборі base. Гілки 1-6 опубліковано. PR лабораторної 5: https://github.com/ZheniaTrochun/db-intro-course/pull/400. PR лабораторної 6: https://github.com/ZheniaTrochun/db-intro-course/pull/401. Формат подання: асинхронна здача.

## Звірка із завданнями

Повторна перевірка 28.11.2026: файли labs у master викладача (6f303648f86e45a3f1026738c6bee8e4730bed78) збігаються з версією fcbed425a9f1470751ce84dd850e9a7b230f24ee, на яку посилаються звіти. Нижче наведено відповідність саме курсу баз даних.

| Вимога | Де виконано / перевірено |
|---|---|
| ЛР2: усі сутності ER, типи, PK/FK, доречні обмеження | db-lab2-library/schema.sql: 6 таблиць, складений PK авторства, CHECK, FK, часткова унікальність, тригери |
| ЛР2: не менше 3-5 рядків на таблицю, виконання | seed.sql: 5/6/6/8/6/10 рядків; results/inspect.txt; 25 перевірок у results/verification.txt |
| ЛР2: короткий опис остаточної схеми | db-lab2-library/REPORT.md |
| ЛР3: усі чотири операції DML, SET/WHERE, перевірка результату | operations.sql Q1-Q7; SELECT до/після змін, транзакція й автоматичні перевірки |
| ЛР3: мета, очікування, успішність кожного запиту | REPORT.md та results/operations.txt |
| ЛР4: 4 агрегатні запити | queries/A1-A4: COUNT/SUM/AVG/MIN/MAX, GROUP BY, HAVING |
| ЛР4: 3 запити з різними JOIN | queries/J1-J3: INNER, LEFT, CROSS |
| ЛР4: 3 підзапити | queries/S1-S3: WHERE, SELECT, HAVING |
| ЛР4: багатотаблична агрегація, опис і результат | A4; REPORT.md; verify.cjs перевіряє точні результати всіх 10 запитів |
| ЛР5: мінімальне покриття ФЗ, ключі, найвища форма | normalization.md, розділи 1-5 |
| ЛР5: етапи 1NF/2NF/3NF, ALTER, кінцевий DDL, ER-зображення | normalize.sql; schema-3nf.sql; model/library-3nf.png; перевірка відсутності втрат через EXCEPT ALL |
| ЛР6: init, db pull, початкова схема | snapshots/00-introspected.prisma; results/introspection.txt |
| ЛР6: нова таблиця, нове поле, видалення поля окремими міграціями | prisma/migrations: edition_review, reader.email, перенесення publisher_name |
| ЛР6: схема, migration_lock, звіт до/після, клієнт | prisma/; migration-notes.md; snapshots/; verify.cjs; results/client.txt |
| ЛР6: працездатність і збереження даних | повторний прогін на свіжій базі, results/replay-*.txt; 25 старих перевірок; migrate status та diff |

Особливість ЛР5: вихідна робоча схема вже у 3NF/BCNF за встановленими ФЗ. Тому практичні кроки нормалізації показано на окремому ненормалізованому імпорті того самого каталогу. Це прямо описано у звіті. Вимога знайти погано структуровані таблиці саме в попередній схемі не має буквального прикладу в нашій робочій моделі; прийнятність навчального імпорту замість такого прикладу слід узгодити з викладачем. Технічні етапи, SQL і перевірки для цього прикладу виконані.

## Запуск

Потрібні Node.js 22 і PostgreSQL 17. Можна використати Docker Compose курсу або встановлений PostgreSQL. SQL також виконується у pgAdmin; наведені скрипти використовують клієнт pg. Служби викладача не змінюються.

Створити порожню навчальну базу library_labs. З кореня репозиторію:

```powershell
cd db-lab2-library
npm ci
cd ..
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab2-library/run.cjs db-lab2-library/schema.sql db-lab2-library/seed.sql db-lab2-library/inspect.sql
node db-lab2-library/verify.cjs
node db-lab2-library/run.cjs db-lab3-library/operations.sql
node db-lab4-library/verify.cjs
node db-lab2-library/run.cjs db-lab5-library/normalize.sql
```

schema.sql і seed.sql завантажити лише один раз у порожню базу. Тести та демонстрації відкочують свої зміни. Для шостої роботи використовувати окрему library_migrations і команди з migration-notes.md: вона розвиває структуру п'ятої роботи. Збережені results отримано реальними запусками PostgreSQL 17.5; вони не замінюють повторний запуск у власному середовищі.
