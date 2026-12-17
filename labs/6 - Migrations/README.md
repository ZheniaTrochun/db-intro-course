# Міграції схем (Alembic)

> Лабораторну роботу виконано та здано на основі курсової роботи з баз даних  
> У роботі використано схему бази даних із попередніх лабораторних робіт

- **Основний репозиторій:** [Trackly](https://github.com/cyjiky/Trackly)
- **Технічна документація (використання Alembic та встановлення проєкту):** [Trackly/docs/README-DEV.md](https://github.com/cyjiky/Trackly/blob/dev/docs/README-DEV)

### Цілі
- Використати Alembic (разом із SQLAlchemy ORM) для керування схемами та дослідити, як Alembic аналізує та змінює схему бази даних
- Застосування міграцій — генерування та застосування змін схеми (таблиць, стовпців, зв'язків) за допомогою команд Alembic (`alembic revision --autogenerate`, `alembic upgrade head`)
- Моделювання за допомогою моделей SQLAlchemy — визначення таблиць та зв'язків у [`./core/models`](./core/models) та перегляд їхнього відображення в PostgreSQL через конфігурацію [`./alembic/env.py`](./alembic/env.py)
- Виконання базових перевірок і запитів до PostgreSQL для підтвердження коректності застосованих міграцій

### Посилання на комміти та PR

| Комміт / PR | Опис |
| :--- | :--- |
| [Commit](https://github.com/cyjiky/Trackly/commit/92e8029576ab70113c273158d144d07a9e8b6d70) | Написання ORM-моделей (таблиці `Users`, `Tasks`, `TaskCategory`) |
| [Commit](https://github.com/cyjiky/Trackly/commit/f2cbab04cd756b4907c5039afe841ea02e983fb6) | Написання ORM-моделей (таблиці `Habits`, `HabitCategory`, `HabitCompletions`) |
| [Commit](https://github.com/cyjiky/Trackly/commit/7b4d90f8dcb8379cd11c7ff6e395435a5a7bfee0) | Написання ORM-моделей (таблиці `Workspace`, `WorkspaceMembers`) |
| [Commit](https://github.com/cyjiky/Trackly/commit/92e8029576ab70113c273158d144d07a9e8b6d70) | Встановлення та налаштування Alembic |
| [Commit](https://github.com/cyjiky/Trackly/commit/ecb1321ef92573784d1f4afdb30b856b05486410) | Створення та застосування міграцій |


### Корисні посилання

- [Alembic Documentation](https://alembic.sqlalchemy.org/en/latest/)
- [SQLAlchemy 2.0 Documentation](https://docs.sqlalchemy.org/en/20/)
- [Trackly (docs/README-DEV.md)](https://github.com/cyjiky/Trackly/blob/dev/docs/README-DEV.md)