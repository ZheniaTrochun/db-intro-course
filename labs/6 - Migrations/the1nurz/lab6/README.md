# Лабораторна робота №6. Міграції схем за допомогою Prisma ORM

**Школа Михайло Володимирович, група ІМ-53, GitHub `the1nurz`**

Предметна область — бібліотека. Міграції додають кілька ISBN для однієї книги, уточнюють назву планової дати повернення та переносять ISBN зі старого стовпця. [Умова лабораторної №6](https://github.com/ZheniaTrochun/db-intro-course/blob/master/labs/6%20-%20Migrations/lab_6.md)

[Звіт і фактичний вивід перевірок](migration-notes.md) · [Схема Prisma](prisma/schema.prisma) · [Історія міграцій](prisma/migrations) · [Демо](demo.cjs)

## Підготовка у Windows PowerShell

Потрібні Node.js 22 від 22.11.0, npm і запущений PostgreSQL. Команди перевірено з Node.js 22.23.3, npm 10.9.9 та PostgreSQL 18.6. Prisma CLI і Prisma Client зафіксовано на версії 6.19.3.

Запустіть PowerShell із каталогу цього README. Можна додати стандартні каталоги інструментів до `PATH` на час сеансу.

```powershell
$env:Path = "$env:LOCALAPPDATA\Programs\nodejs;$env:ProgramFiles\nodejs;$env:ProgramFiles\PostgreSQL\18\bin;$env:Path"
Get-Command node.exe, npm.cmd, npx.cmd, psql.exe, createdb.exe -ErrorAction Stop | Out-Null
$env:PGCLIENTENCODING = 'UTF8'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

if (-not (Test-Path -LiteralPath '.env')) {
    Copy-Item -LiteralPath '.env.example' -Destination '.env'
}
```

У `.env` задайте `DATABASE_URL` зі своїми адресою, портом, роллю й паролем PostgreSQL. Роль має мати право створювати тестові бази. Збережіть формат одного рядка з подвійними лапками, як у шаблоні. Спеціальні символи в імені або паролі закодуйте для URL. Нижче з цього URL беруться реквізити для `psql` і `createdb`, а назва бази перемикається окремо для кожного сценарію.

```powershell
$baseUrl = [Uri]((Get-Content -Raw -LiteralPath '.env').Trim() -replace '^DATABASE_URL="|"$', '')
$pgLogin, $pgPassword = $baseUrl.UserInfo -split ':', 2
$pg = @('-h', $baseUrl.Host, '-p', [string]$baseUrl.Port, '-U', [Uri]::UnescapeDataString($pgLogin))
$env:PGPASSWORD = [Uri]::UnescapeDataString($pgPassword)

function Use-LabDatabase([string]$Database) {
    $target = [UriBuilder]::new($baseUrl)
    $target.Path = $Database
    $env:DATABASE_URL = $target.Uri.AbsoluteUri
}

function Invoke-Lab {
    $program = $args[0]
    $commandArgs = @($args | Select-Object -Skip 1)
    & $program @commandArgs
    if ($LASTEXITCODE -ne 0) {
        throw "$program завершився з кодом $LASTEXITCODE"
    }
}

Invoke-Lab npm.cmd ci
```

## Сценарій 1. Оновлення заповненої бази лабораторної №5

Вкажіть шлях до своєї лабораторної №5. Її файли також доступні в [гілці `lab5` студентського форку](https://github.com/the1nurz/db-intro-course/tree/lab5/labs/5%20-%20Normalization/the1nurz/lab5). Для повторного виконання використайте нову назву бази.

```powershell
$lab5 = 'D:\proga2kyrs\bd\5\labs\5 - Normalization\the1nurz\lab5'
$upgrade = 'library_lab6_upgrade_replay'

Invoke-Lab createdb.exe @pg $upgrade
foreach ($file in 'source.sql', 'schema.sql', 'normalize.sql', 'tests.sql') {
    Invoke-Lab psql.exe -X @pg -d $upgrade -v ON_ERROR_STOP=1 -f (Join-Path $lab5 $file)
}
```

`source.sql` створює `lab5_source` і завантажує зразок, `schema.sql` створює нормалізовані таблиці в `public`, а `normalize.sql` переносить дані. `tests.sql` повертає `passed = 22`, `failed = 0` і відкочує власні тестові зміни.

У початковому зразку всі ISBN дорівнюють `NULL`. Для перевірки перенесення непорожніх значень додайте три контрольні записи після тестів №5.

```powershell
$fixtures = "INSERT INTO public.book (book_id, title, isbn) VALUES (60001, 'ISBN-13 fixture', '9780306406157'), (60002, 'Repeated ISBN-13 fixture', '9780306406157'), (60003, 'ISBN-10 fixture', '0306406152');"
Invoke-Lab psql.exe -X @pg -d $upgrade -v ON_ERROR_STOP=1 -c $fixtures

Use-LabDatabase $upgrade
Invoke-Lab npx.cmd prisma migrate resolve --applied 0_baseline
Invoke-Lab npx.cmd prisma migrate deploy
Invoke-Lab npx.cmd prisma validate
Invoke-Lab npx.cmd prisma migrate status
Invoke-Lab npx.cmd prisma generate
Invoke-Lab npm.cmd run demo

Invoke-Lab psql.exe -X @pg -d $upgrade -v ON_ERROR_STOP=1 -c 'SELECT loan_id, planned_return_date FROM public.loan WHERE loan_id = 2; SELECT book_id, isbn FROM public.book_isbn WHERE book_id >= 60001 ORDER BY book_id, isbn;'
```

Очікувана дата для позики №2 — `2026-10-15`. В останньому запиті мають бути три пари `book_id, isbn` із контрольних записів. Поточну схему PostgreSQL можна переглянути командою `npx.cmd prisma db pull --print`.

## Сценарій 2. Розгортання на порожній базі

```powershell
$fresh = 'library_lab6_fresh_replay'

Invoke-Lab createdb.exe @pg $fresh
Use-LabDatabase $fresh
Invoke-Lab npx.cmd prisma migrate deploy
Invoke-Lab npx.cmd prisma validate
Invoke-Lab npx.cmd prisma migrate status
Invoke-Lab npx.cmd prisma generate
Invoke-Lab npm.cmd run demo
```

У цьому сценарії Prisma виконує всі чотири SQL-міграції, починаючи з `0_baseline`. У двох сценаріях `migrate status` показує чотири міграції і `Database schema is up to date!`.

Демо вставляє книгу з ID `-600` та її ISBN під час першого запуску, читає ідентифікатор разом із книгою та виводить JSON. Наступні запуски використовують ту саму пару ключів.

## Окрема перевірка baseline

Виконайте SQL початкової міграції в новій базі та повторіть тести №5 на відтвореній схемі. Змінна `$lab5` має вказувати на каталог SQL-файлів, як у першому сценарії.

```powershell
$baseline = 'library_lab6_baseline_replay'
Invoke-Lab createdb.exe @pg $baseline
Invoke-Lab psql.exe -X @pg -d $baseline -v ON_ERROR_STOP=1 -f 'prisma/migrations/0_baseline/migration.sql'
foreach ($file in 'source.sql', 'normalize.sql', 'tests.sql') {
    Invoke-Lab psql.exe -X @pg -d $baseline -v ON_ERROR_STOP=1 -f (Join-Path $lab5 $file)
}

Remove-Item Env:DATABASE_URL, Env:PGPASSWORD -ErrorAction SilentlyContinue
```
