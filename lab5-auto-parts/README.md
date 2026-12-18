# Лабораторна робота №5 — Normalization

**Виконав:** Биченко Роман В'ячеславович, ІМ-54

**Тема:** нормалізація бази інтернет-магазину автозапчастин.

## Файли

| Файл | Призначення |
|---|---|
| `denormalized.sql` | UNF та незалежні записи |
| `anomalies.sql` | 1NF, демонстрація INSERT, UPDATE, DELETE |
| `normalization.sql` | Декомпозиція до 2NF та 3NF |
| `schema.sql` | Фінальні таблиці 3NF |
| `data.sql` | Перенесення даних |
| `tests.sql` | 21 перевірка |
| [normalization.md](normalization.md) | Звіт, ФЗ, ключі, етапи та результати |
| [diagrams/er-diagram.png](diagrams/er-diagram.png) | Фінальна ER-діаграма |
| [diagrams/er-diagram.drawio](diagrams/er-diagram.drawio) | Вихідний файл діаграми |
| `screenshots/` | Скриншоти виконання |

## Підготовка

Потрібен PostgreSQL. Використано PostgreSQL 17, локальний порт 5433. Початкову схему та дані взято з [лабораторної №2](https://github.com/ZheniaTrochun/db-intro-course/pull/339). Завантажити `schema.sql` та `data.sql` з її гілки [lab-2](https://github.com/RomanBychenko/db-intro-course/tree/lab-2/lab2-auto-parts) в окрему папку (не замінювати однойменні файли лабораторної №5).

Створити нову порожню базу `auto_parts_lab5`, завантажити в неї спочатку `schema.sql` та `data.sql` лабораторної №2. Наприклад, у PowerShell, з кореня репозиторію:

```powershell
$psql = "C:\Program Files\PostgreSQL\17\bin\psql.exe"
$setup = Join-Path $env:TEMP ("lab5-setup-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $setup
# Якщо гілки lab-2 немає локально:
# git fetch https://github.com/RomanBychenko/db-intro-course.git lab-2:lab-2

git archive --format=zip --output="$setup\lab2.zip" lab-2 lab2-auto-parts/schema.sql lab2-auto-parts/data.sql
Expand-Archive -LiteralPath "$setup\lab2.zip" -DestinationPath $setup
& $psql -h localhost -p 5433 -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE auto_parts_lab5;"
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab5 -X -v ON_ERROR_STOP=1 -f "$setup\lab2-auto-parts\schema.sql"
& $psql -h localhost -p 5433 -U postgres -d auto_parts_lab5 -X -v ON_ERROR_STOP=1 -f "$setup\lab2-auto-parts\data.sql"
```

Порт, ім'я користувача та шлях до psql за потреби змінити. При помилці зупинити запуск.

## Порядок виконання

З кореня репозиторію:

```powershell
$files = "denormalized.sql", "anomalies.sql", "normalization.sql", "schema.sql", "data.sql", "tests.sql"
foreach ($file in $files) {
    & $psql -h localhost -p 5433 -U postgres -d auto_parts_lab5 -X -P pager=off -v ON_ERROR_STOP=1 -f ".\lab5-auto-parts\$file"
    if ($LASTEXITCODE -ne 0) { break }
}
```

Перші п'ять файлів запускати один раз у підготовленій базі. `tests.sql` можна запускати повторно. Для нового повного запуску підготувати іншу порожню базу або окремо очистити лише демонстраційні схеми, якщо це потрібно; початкову схему `public` не видаляти.

## Очікуваний результат

- `public` — 7 початкових таблиць, 46 записів.
- `norm_demo` — UNF, 1NF, 2NF та представлення для 3NF.
- `norm_final` — 7 таблиць, 46 записів, 3NF.
- 21/21 тестів PASS, успішні оплати 8350 грн.

Деталі та обмеження описані у [normalization.md](normalization.md). Початкові таблиці не модифікуються. Результати запуску підтверджені скриншотами.
