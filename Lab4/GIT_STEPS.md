# Git steps for Lab 4

## 1. Створення гілки

```bash
git checkout master
git pull
git checkout -b lab4
```

## 2. Основні коміти

Структура лабораторної:

```text
Lab4/
├── screenshots/
│   ├── README.md
│   └── schema_reference.png
├── queries.sql
├── report_lab4.md
├── report_lab4.pdf
├── README.md
└── GIT_STEPS.md
```

Рекомендовані коміти:

```bash
git add Lab4
git commit -m "Lab 4: add project structure"
```

```bash
git add Lab4/queries.sql
git commit -m "Lab 4: add OLAP queries"
```

```bash
git add Lab4/README.md
git commit -m "Lab 4: add README"
```

```bash
git add Lab4/report_lab4.md
git commit -m "Lab 4: add markdown report"
```

```bash
git add Lab4/report_lab4.pdf
git commit -m "Lab 4: add PDF report"
```

```bash
git add Lab4/screenshots/README.md
git commit -m "Lab 4: add screenshot instructions"
```

```bash
git add Lab4/screenshots/schema_reference.png
git commit -m "Lab 4: add schema reference"
```

```bash
git add Lab4/GIT_STEPS.md
git commit -m "Lab 4: add git workflow"
```

## 3. Скріншоти виконання

Після виконання всіх SQL-запитів у PostgreSQL додати реальні скріншоти:

```bash
git add Lab4/screenshots/
git commit -m "Lab 4: add execution screenshots"
```

## 4. Фінальний звіт

Після вставки скріншотів у `report_lab4.md` та повторної генерації PDF:

```bash
git add Lab4/report_lab4.md Lab4/report_lab4.pdf
git commit -m "Lab 4: finalize report with execution screenshots"
```

## 5. Push

```bash
git push -u origin lab4
```

Якщо гілка вже була запушена:

```bash
git push origin lab4
```

## 6. Pull Request

Створити Pull Request:

```text
base repository: ZheniaTrochun/db-intro-course
base: master

head repository: Oleksandr-C-S/db-intro-course
compare: lab4
```

Назва PR:

```text
Лабораторна робота №4 - ІМ-о51 - без захисту
```

Перед створенням PR переконатися, що в `Lab4/` є:

- `queries.sql`;
- `README.md`;
- `report_lab4.md`;
- `report_lab4.pdf`;
- `GIT_STEPS.md`;
- `screenshots/README.md`;
- `screenshots/schema_reference.png`;
- усі реальні скріншоти виконання запитів.
