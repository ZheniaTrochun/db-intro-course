# Лабораторна робота №4 — OLAP

**Виконав:** Биченко Роман В'ячеславович, ІМ-54

**Предмет:** Бази даних

**Предметна область:** інтернет-магазин автозапчастин.

## Мета

Навчитися отримувати статистику з бази даних за допомогою агрегатних функцій, групування, об'єднань таблиць і підзапитів.

## Файли

| Файл | Призначення |
|---|---|
| [aggregation.sql](aggregation.sql) | 6 запитів A1–A6 |
| [joins.sql](joins.sql) | 5 запитів J1–J5 |
| [subqueries.sql](subqueries.sql) | 3 запити S1–S3 |
| [analytics.sql](analytics.sql) | 2 запити M1–M2 |
| [tests.sql](tests.sql) | 17 перевірок контрольних значень |
| [REPORT.md](REPORT.md) | Пояснення запитів та результати |
| [screenshots/](screenshots/) | Результати локального виконання |

## Підготовка бази

Використовується PostgreSQL та початковий набір із 46 записів лабораторної №2 ([PR #339](https://github.com/ZheniaTrochun/db-intro-course/pull/339)). Файли схеми та даних не дублюються у PR четвертої лабораторної. Зміни з транзакцій лабораторної №3 для цього набору не використовуються.

Якщо гілка `lab-2` вже є локально, можна отримати потрібні файли через `git archive`. Інакше спочатку отримати її з форка. Команди нижче виконуються з кореня репозиторію в PowerShell:

```powershell
# Виконати fetch, лише якщо потрібної гілки немає локально.
# git fetch https://github.com/RomanBychenko/db-intro-course.git lab-2:lab-2
$setup = Join-Path $env:TEMP ("lab4-setup-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $setup

git archive --format=zip --output="$setup\lab2.zip" lab-2 lab2-auto-parts/schema.sql lab2-auto-parts/data.sql
Expand-Archive -LiteralPath "$setup\lab2.zip" -DestinationPath $setup

$psql = "C:\Program Files\PostgreSQL\17\bin\psql.exe"
& $psql -h localhost -p 5433 -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE auto_parts_lab4;"
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab4 -X -v ON_ERROR_STOP=1 -f "$setup\lab2-auto-parts\schema.sql"
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab4 -X -v ON_ERROR_STOP=1 -f "$setup\lab2-auto-parts\data.sql"
```

На моєму комп'ютері використано PostgreSQL 17 та порт 5433. На іншому комп'ютері шлях до psql, порт і користувач можуть відрізнятися. Пароль вводиться під час підключення. Якщо база вже створена та заповнена початковими даними, повторно створювати її або запускати schema.sql та data.sql не потрібно. У разі помилки підготовки слід зупинитися й перевірити її причину.

## Порядок запуску

```powershell
$psql = "C:\Program Files\PostgreSQL\17\bin\psql.exe"
foreach ($file in @("aggregation.sql", "joins.sql", "subqueries.sql", "analytics.sql", "tests.sql")) {
    & $psql -h localhost -p 5433 -U postgres -d auto_parts_lab4 -X -P pager=off -v ON_ERROR_STOP=1 -f ".\lab4-auto-parts\$file"
    if ($LASTEXITCODE -ne 0) { throw "SQL execution failed: $file" }
}
```

Також файли можна відкрити у Query Tool pgAdmin для бази `auto_parts_lab4` і виконувати запити по черзі. Аналітичні запити та тести не змінюють дані, тому їх можна виконувати повторно.

## Очікуваний результат

- 10 товарів, середня ціна 912 грн, мінімальна 250 грн, максимальна 2400 грн.
- Сума успішних оплат — 8350 грн.
- Результати JOIN: 10, 6, 11, 10 і 25 рядків відповідно.
- 17 рядків у результаті tests.sql, усі зі статусом PASS; passed_tests = 17.
- Початкові 46 записів залишаються без змін.

Тести перевіряють контрольні значення саме цього набору даних; статус FAIL виводиться у таблиці результатів, а не як SQL-помилка. Пояснення та фактичні результати кожного запиту наведені у звіті.
