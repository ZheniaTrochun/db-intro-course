# Лабораторна робота №2

## Тема

Перетворення ER-діаграми TaskFlow на реляційну схему PostgreSQL

## Створені таблиці

- `users` - користувачі системи
- `projects` - проєкти
- `project_members` - участь користувачів у проєктах та їхні ролі
- `tasks` - завдання проєктів
- `comments` - коментарі до завдань
- `labels` - глобальні мітки
- `task_labels` - зв’язок між завданнями та мітками

## Структура таблиць

| Таблиця | Стовпці | Первинний ключ |
|---|---|---|
| users | user_id, name, email | user_id |
| projects | project_id, name, description | project_id |
| project_members | project_id, user_id, role | (project_id, user_id) |
| tasks | task_id, project_id, title, status, priority, created_at, due_date, assignee_id, estimated_hours, completed_at | task_id |
| comments | comment_id, task_id, author_id, body, created_at | comment_id |
| labels | label_id, name | label_id |
| task_labels | task_id, label_id | (task_id, label_id) |

## Зовнішні ключі

| Таблиця | Стовпець | Посилається на |
|---|---|---|
| project_members | project_id | projects(project_id) |
| project_members | user_id | users(user_id) |
| tasks | project_id | projects(project_id) |
| tasks | (project_id, assignee_id) | project_members(project_id, user_id) |
| comments | task_id | tasks(task_id) |
| comments | author_id | users(user_id) |
| task_labels | task_id | tasks(task_id) |
| task_labels | label_id | labels(label_id) |

## Ключі та обмеження

- Усі таблиці мають первинні ключі
- `project_members` має складений первинний ключ `(project_id, user_id)`
- `task_labels` має складений первинний ключ `(task_id, label_id)`
- Адреса електронної пошти користувача є унікальною
- Ролі можуть мати значення `manager` або `member`
- Статуси завдань: `todo`, `in_progress`, `done`, `blocked`
- Пріоритет завдання обмежений значеннями від 1 до 5
- Оцінка завдання в годинах має бути додатною
- Дедлайн не може передувати даті створення завдання
- Складений зовнішній ключ `(project_id, assignee_id)` гарантує, що виконавець є учасником відповідного проєкту
- Для завершеного завдання дата `completed_at` повинна бути заповнена
- Для незавершеного завдання дата `completed_at` повинна бути порожньою

## Порядок виконання та перевірка

1. Створити порожню базу даних PostgreSQL.
2. Виконати [schema.sql](schema.sql) для створення таблиць,
   первинних і зовнішніх ключів та обмежень.
3. Виконати [seed.sql](seed.sql) для заповнення таблиць тестовими даними.
4. Перевірити вміст кожної таблиці за допомогою SELECT *.

## Результати виконання

Після виконання обох скриптів створено 7 таблиць
і заповнено їх тестовими даними.

|Таблиця|Кількість рядків|Результат|
|---|---:|---|
|users|5| [Скріншот](users.png) |
|projects|3| [Скріншот](projects.png) |
|project_members|8| [Скріншот](project_members.png) |
|tasks|7| [Скріншот](tasks.png) |
|comments|6| [Скріншот](comments.png) |
|labels| 5 | [Скріншот](labels.png) |
|task_labels| 9 | [Скріншот](task_labels.png) |

## Висновок

Під час лабораторної роботи ER-діаграму TaskFlow перетворено
на реляційну схему PostgreSQL. Створено таблиці, визначено ключі
та обмеження цілісності. Усі таблиці успішно заповнено
тестовими даними.
