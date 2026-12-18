# Лабораторна 6. Міграції бібліотеки у Prisma

Брюховецький Євген Вадимович, ІМ-51.

## Початкова схема

Основа - [схема лабораторної 5](https://github.com/zxromxnd/db-intro-course/blob/lab5-library/db-lab5-library/schema-3nf.sql) та [дані лабораторної 2](https://github.com/zxromxnd/db-intro-course/blob/lab2-library/db-lab2-library/seed.sql). Для міграцій використано окрему базу library_migrations, щоб лабораторні 2-5 залишалися відтворюваними на початковій схемі.

Версії: PostgreSQL 17.5, Node.js 22.11.0, Prisma і @prisma/client 6.19.0. Версії npm зафіксовано в package-lock.json. Використано API Prisma 6 зі звичайним PrismaClient; оновлення на іншу основну версію не потрібне для повторення роботи.

Виконано prisma init і db pull. [Вивід інтроспекції](results/introspection.txt) та [початкові шість моделей](snapshots/00-introspected.prisma) збережено. Генератор налаштовано як prisma-client-js для скрипту CommonJS. Приклад підключення міститься в [.env.example](.env.example), справжній .env і node_modules не комітяться.

Початкова міграція [0_init](prisma/migrations/0_init/migration.sql) містить повний DDL лабораторної 5. На вже заповненій базі її позначено виконаною через migrate resolve --applied 0_init. Це зберігає існуючі дані. На новій порожній базі цей SQL виконується звичайно. CHECK, відкладені тригери та частковий індекс збережено в SQL: файл Prisma не відображає їх повністю.

## 1. Нова таблиця відгуків

До: таблиці відгуків немає. Після: [edition_review](prisma/migrations/20261120220018_add_edition_review/migration.sql), повний стан - [01-review.prisma](snapshots/01-review.prisma).

```prisma
model edition_review {
  review_id  Int     @id @default(autoincrement())
  reader_id  Int
  edition_id Int
  rating     Int
  note       String?
  reader     reader  @relation(fields: [reader_id], references: [reader_id], onDelete: Restrict, onUpdate: NoAction)
  edition    edition @relation(fields: [edition_id], references: [edition_id], onDelete: Restrict, onUpdate: NoAction)
  @@unique([reader_id, edition_id])
  @@index([edition_id])
}
```

Один зареєстрований читач може залишити один відгук на видання, незалежно від конкретного примірника. Попередня видача не є передумовою відгуку. Оцінка від 1 до 5, коментар необов'язковий. До згенерованої міграції перед застосуванням додано CHECK діапазону, додатного ID та непорожнього заповненого коментаря. Видалення читача або видання з відгуками блокує FK.

Команди: migrate dev --name add_edition_review --create-only, доповнення SQL, migrate dev --skip-generate. [Застосування](results/01-add-review.txt).

## 2. Нове поле читача

До: reader має reader_id, given_name, family_name, phone. Після: додано email String?, тобто:

```sql
ALTER TABLE reader ADD COLUMN email TEXT;
```

Наявні читачі отримали NULL. Це додатковий контакт, він не замінює обов'язковий телефон. Унікальність і перевірку формату email не вводимо: спільна адреса дозволена, формат має перевіряти майбутній застосунок. [Міграція](prisma/migrations/20261121214725_add_reader_email/migration.sql), [стан схеми](snapshots/02-email.prisma), [застосування](results/02-reader-email.txt).

Команда: migrate dev --name add_reader_email --skip-generate.

## 3. Видалення старого стовпця з перенесенням даних

До: edition.publisher_name String?. Після: edition.publisher_id Int? та зв'язок із publisher(publisher_id PK, name UNIQUE). [Міграція](prisma/migrations/20261121214830_move_publisher_drop_old_column/migration.sql), [стан схеми](snapshots/03-publisher.prisma).

```sql
INSERT INTO publisher(name)
SELECT DISTINCT publisher_name FROM edition
WHERE publisher_name IS NOT NULL ORDER BY publisher_name;
UPDATE edition e SET publisher_id=p.publisher_id
FROM publisher p WHERE p.name=e.publisher_name;
SET CONSTRAINTS ALL IMMEDIATE;
ALTER TABLE edition DROP COLUMN publisher_name;
```

Тепер назва видавництва редагується в одному місці. У межах цього каталогу однакова точна назва позначає одне видавництво; різні юридичні особи з однаковою назвою не моделюються. Це розширення моделі, а не твердження, що попередня схема порушувала 3NF. Невідоме видавництво залишається NULL. П'ять заповнених назв перетворено на три видавництва, усі шість відповідностей перевірено.

Prisma спочатку пропонував drop+add без переносу. Файл створено командою migrate dev --name move_publisher_drop_old_column --create-only на порожній копії схеми, потім доповнено переносом та перевіркою даних. На заповненій базі перша спроба виявила pending trigger events: після UPDATE потрібно виконати відкладені перевірки перед ALTER. Транзакція відкотилася, наявність п'яти старих значень перевірено. Невдалу спробу позначено rolled-back; виправлену міграцію застосовано через migrate deploy без reset. [Успішне застосування](results/03-publisher.txt). Остаточний файл також застосовано через migrate dev на чистій копії: [результат](results/empty-replay.txt).

## Перевірка клієнтом та повторне відтворення

[verify.cjs](verify.cjs) через Prisma Client додає відгук, змінює email та читає відгук разом із читачем, виданням і видавництвом. Порівнює точні значення; потім відкочує демонстраційну транзакцію. Окремо перевіряє відхилення оцінки 6, невідомого читача та другого відгуку тієї самої пари.

Фрагмент [фактичного виводу](results/client.txt):

```text
PASS original row counts and all six publisher values preserved
PASS Prisma Client INSERT, UPDATE and related SELECT
PASS demonstration rolled back; original data preserved
ALL PRISMA CHECKS PASSED
```

[25 перевірок попередніх обмежень](results/legacy-constraints.txt) теж пройдені: дати, FK, ім'я автора, мінімальний склад каталогу та конкурентна видача залишилися захищеними. [migrate status](results/status.txt) показує актуальну схему, [migrate diff](results/schema-diff.txt) не виявляє різниці в об'єктах, які підтримує Prisma. Непідтримувані CHECK/тригери перевірено окремими тестами, а не лише цим diff.

Повний перехід повторено на новій заповненій базі library_review_20261128 після остаточного оформлення SQL: [початковий DDL і дані](results/replay-load.txt), [baseline](results/replay-baseline.txt), [усі міграції](results/replay-migrations.txt), [Prisma Client](results/replay-client.txt), [обмеження](results/replay-constraints.txt). Збережено 5 авторів, 6 видань, 6 авторств, 8 примірників, 6 читачів, 10 видач. Тестові відгуки відкочуються.

## Як повторити

Створити окрему порожню базу library_migrations у PostgreSQL через pgAdmin або psql. З кореня репозиторію виконати:

```powershell
cd db-lab2-library
npm ci
cd ..
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_migrations'
node db-lab2-library/run.cjs db-lab5-library/schema-3nf.sql db-lab2-library/seed.sql
cd db-lab6-library
npm ci
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma generate
node verify.cjs
node ../db-lab2-library/verify.cjs
npx prisma migrate status
```

Порт і пароль замінити на свої. Початкові DDL/seed і resolve виконуються лише під час першого підключення цієї бази. Для повторних перевірок достатньо verify.cjs. Для нових змін використовувати migrate dev у власній навчальній базі. migrate reset не потрібен.

## Відповідність вимогам

Ініціалізація та інтроспекція - початкова схема і results/introspection.txt. Нова таблиця, зміна існуючої й видалення стовпця - три окремі міграції та коміти. До/після - розділи 1-3 і snapshots. Повна схема та migration_lock.toml - prisma/. Вставка й читання клієнтом - verify.cjs та results/client.txt. Застосунок/API не створювався, оскільки завдання їх не вимагає.

[Завдання курсу](https://github.com/ZheniaTrochun/db-intro-course/blob/fcbed425a9f1470751ce84dd850e9a7b230f24ee/labs/6%20-%20Migrations/lab_6.md). [Prisma: baseline](https://www.prisma.io/docs/orm/v6/prisma-migrate/workflows/baselining), [редагування міграції до застосування](https://www.prisma.io/docs/orm/v6/prisma-migrate/workflows/customizing-migrations).

## Підготовка окремої гілки PR

Цей PR містить лише файли лабораторної 6. Залежності попередніх робіт отримати з їхніх гілок. Команди виконати з кореня власної локальної копії репозиторію перед наведеним вище запуском. Вони додають файли лише до робочої папки, без коміту.

```powershell
git fetch https://github.com/zxromxnd/db-intro-course.git lab2-library
git restore --source=FETCH_HEAD --worktree -- db-lab2-library
git fetch https://github.com/zxromxnd/db-intro-course.git lab5-library
git restore --source=FETCH_HEAD --worktree -- db-lab5-library
npm ci --prefix db-lab2-library
```
