# Лабораторна робота №6 — Migrations

Биченко Роман В'ячеславович, група ІМ-54

Предметна область: інтернет-магазин автозапчастин. Робота продовжує [лабораторну №5](https://github.com/ZheniaTrochun/db-intro-course/pull/357). Початковий набір даних взято з [лабораторної №2](https://github.com/ZheniaTrochun/db-intro-course/pull/339).

## Середовище

- PostgreSQL 17, локальний порт 5433.
- Node.js 24.12.0, npm 11.6.2.
- Prisma ORM та Prisma Client 6.19.3 (версії зафіксовані в package-lock.json).
- PowerShell, VS Code, Prisma Studio.

## Файли

- `prisma/schema.prisma` — фінальна схема з 8 моделями.
- `prisma/migrations/` — початкова міграція та три зміни схеми.
- `prisma.config.ts` — конфігурація Prisma.
- `.env.example` — шаблон підключення без пароля.
- `test-client.js` — перевірки через Prisma Client.
- `verification.sql` — контроль структури та даних у PostgreSQL.
- `migration-notes.md` — опис міграцій, результатів і скриншоти.

## 1. Підготовка

Відкрити PowerShell у папці `lab6-auto-parts` і виконати:

```powershell
npm.cmd ci
Copy-Item .env.example .env
```

У локальному `.env` замінити `YOUR_PASSWORD` на пароль PostgreSQL (спеціальні символи в паролі потрібно URL-кодувати). Не додавати `.env` до Git. Шаблон вказує на `auto_parts_lab6_recovery`, схему `norm_final`.

Для команд нижче:

```powershell
$psql = "C:\Program Files\PostgreSQL\17\bin\psql.exe"
$pgdump = "C:\Program Files\PostgreSQL\17\bin\pg_dump.exe"
```

## 2. Відтворення з існуючої бази лабораторної №5

Цей варіант використовувався під час відновлення. Виконувати лише для нової порожньої бази. Якщо база вже існує та міграції застосовані, перейти до розділу 4. У разі помилки зупинитися, не запускати reset.

```powershell
& $psql -h localhost -p 5433 -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE auto_parts_lab6_recovery;"
$dump = Join-Path $env:TEMP ("lab6-" + [guid]::NewGuid().ToString("N") + ".sql")
& $pgdump -h localhost -p 5433 -U postgres -d auto_parts_lab5 --schema=norm_final --no-owner --no-privileges -f $dump
# Продовжувати, тільки якщо $LASTEXITCODE дорівнює 0.
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab6_recovery -X -v ON_ERROR_STOP=1 --single-transaction -f $dump
npx.cmd prisma migrate status
```

Переконатися, що Prisma підключена саме до `auto_parts_lab6_recovery`. Після успішного імпорту початкових 7 таблиць:

```powershell
npx.cmd prisma migrate resolve --applied 0_init
npx.cmd prisma migrate deploy
```

`resolve` реєструє вже наявну початкову схему, а `deploy` застосовує три наступні міграції. Не використовувати `resolve --applied` для порожньої бази без таблиць.

## 3. Альтернативна перевірка початкового SQL з нуля

Для окремого тесту можна створити порожню базу `auto_parts_lab6_replay`, виконати `0_init/migration.sql` через psql у схемі `norm_final`, завантажити початковий `lab2-auto-parts/data.sql` з гілки `lab-2`, зареєструвати baseline та застосувати наступні міграції. Дані треба завантажувати до міграції перенесення описів, а не після неї.

Приклад команд для чистої бази (з папки лабораторної; після кожної помилки зупинитися):

```powershell
& $psql -h localhost -p 5433 -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE auto_parts_lab6_replay;"
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab6_replay -X -v ON_ERROR_STOP=1 -1 -c "CREATE SCHEMA IF NOT EXISTS norm_final; SET search_path TO norm_final;" -f "prisma/migrations/0_init/migration.sql"

$setup = Join-Path $env:TEMP ("lab6-seed-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $setup
git -C .. fetch https://github.com/RomanBychenko/db-intro-course.git lab-2
git -C .. archive --format=zip --output="$setup\seed.zip" FETCH_HEAD lab2-auto-parts/data.sql
Expand-Archive -LiteralPath "$setup\seed.zip" -DestinationPath $setup
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab6_replay -X -v ON_ERROR_STOP=1 -c "SET search_path TO norm_final;" -f "$setup\lab2-auto-parts\data.sql"
```

Тимчасово змінити назву бази в локальному `.env` на `auto_parts_lab6_replay`, перевірити адресу через `npx.cmd prisma migrate status`, потім виконати `npx.cmd prisma migrate resolve --applied 0_init` та `npx.cmd prisma migrate deploy`. Для SQL-перевірки в розділі 4 також змінити назву бази на `auto_parts_lab6_replay`. Після тесту повернути `.env` до `auto_parts_lab6_recovery`.

## 4. Порядок перевірки

```powershell
npx.cmd prisma migrate status
npx.cmd prisma validate
npx.cmd prisma generate
npm.cmd test
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab6_recovery -X -P pager=off -v ON_ERROR_STOP=1 -f ".\verification.sql"
npx.cmd prisma studio
```

Очікується: 4 завершені міграції, 6/6 перевірок Prisma Client, 18/18 SQL-перевірок (усі рядки PASS), 8 бізнес-таблиць, 10 товарів і 10 описів. Сума успішних оплат — 8350 грн. `verification.sql` тільки читає дані; статуси PASS/FAIL необхідно перевірити у виводі. Тестовий товар створюється і видаляється в транзакції, тому дані залишаються, хоча sequence може збільшитися. Тести розраховані саме на початкові демонстраційні дані.

Prisma Studio відкривається на http://localhost:5555. Переглянути `products` і `product_details`, зупинити через Ctrl+C.

## Примітки

Робота локальна, не призначена для production. Під час встановлення Prisma npm повідомив про 4 вразливості високого рівня; примусове оновлення залежностей не проводилося. Реальні паролі, `node_modules/` та `generated/` не комітяться. Деталі виправлення конфлікту міграцій — у звіті.
