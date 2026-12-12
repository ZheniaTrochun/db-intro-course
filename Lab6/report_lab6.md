# Лабораторна робота №6

**Тема:** Робота з Prisma ORM та міграціями бази даних\
**Студент:** Чакун Олександр\
**Група:** ІМ-о51\
**Номер у списку:** 18\
**Рік:** 2026

## Мета роботи

Ознайомитися з Prisma ORM, виконати інтроспекцію існуючої PostgreSQL
бази даних, зафіксувати початкову схему, внести зміни до моделі даних,
створити та застосувати міграцію, перевірити згенерований SQL і
результат у Prisma Studio.

## Використані засоби

-   PostgreSQL 17;
-   Prisma ORM 7;
-   Node.js / npm;
-   Docker Compose;
-   Visual Studio Code / GitHub Codespaces;
-   база даних VideoHub.

## Хід роботи

### 1. Ініціалізація Prisma та отримання початкової схеми

Для підключення Prisma було створено конфігурацію проєкту та вказано
підключення до PostgreSQL через змінну `DATABASE_URL`. Існуючу структуру
бази даних VideoHub було отримано командою:

``` bash
npx prisma db pull
```

У результаті Prisma виконала інтроспекцію п'яти початкових моделей:
`users`, `videos`, `comments`, `video_likes`, `subscriptions`. Отриману
схему збережено у файлі `initial_schema.prisma`.

![Початкова схема Prisma](screenshots/01_initial_schema.png)

### 2. Зміни у схемі

У початкову Prisma-схему внесено дві зміни:

1.  Для поля `videos.title` збільшено максимальну довжину з
    `VARCHAR(200)` до `VARCHAR(255)`.
2.  Додано нову модель `playlists`, яка містить ідентифікатор плейлиста,
    користувача-власника, назву, опис і дату створення. Між `playlists`
    та `users` створено зв'язок через поле `user_id`.

Схему перевірено командами:

``` bash
npx prisma format
npx prisma validate
```

Prisma підтвердила, що схема є валідною.

![Зміни у schema.prisma](screenshots/02_schema_changes.png)

### 3. Початкова baseline-міграція

Оскільки база VideoHub існувала до підключення Prisma Migrate, початкову
структуру було зафіксовано як baseline. Для цього створено початковий
SQL-файл міграції та позначено міграцію `0_init` як уже застосовану.

Це дозволило Prisma Migrate працювати з існуючою базою без повторного
створення початкових таблиць.

### 4. Створення та застосування міграції

Для внесених змін виконано:

``` bash
npx prisma migrate dev --name add_playlists_and_expand_video_title
```

Prisma створила нову міграцію та успішно застосувала її до PostgreSQL.
Після виконання команда повідомила, що база даних синхронізована зі
схемою.

![Виконання prisma migrate dev](screenshots/03_migrate_dev.png)

### 5. Аналіз згенерованого SQL

У згенерованому `migration.sql` Prisma:

-   змінила тип `videos.title` на `VARCHAR(255)`;
-   створила таблицю `playlists`;
-   створила первинний ключ `playlists_pkey`;
-   додала зовнішній ключ `playlists.user_id`, який посилається на
    `users.user_id`;
-   для зовнішнього ключа використано `ON DELETE CASCADE`.

![SQL згенерованої міграції](screenshots/04_migration_sql.png)

### 6. Перевірка у Prisma Studio

Після застосування міграції запущено:

``` bash
npx prisma studio
```

У Prisma Studio відображаються існуючі таблиці VideoHub та нова таблиця
`playlists`. Дані у початкових таблицях збережені, а таблиця
`_prisma_migrations` містить інформацію про виконані міграції.

![Перевірка бази у Prisma Studio](screenshots/05_prisma_studio.png)

### 7. Фінальна Prisma-схема

Після успішної міграції актуальну схему збережено у
`final_schema.prisma`. У ній присутнє змінене поле `videos.title` з
`VARCHAR(255)` та нова модель `playlists`.

![Фінальна схема Prisma](screenshots/06_final_schema.png)

## Результат

У ході лабораторної роботи існуючу PostgreSQL базу VideoHub підключено
до Prisma ORM. Виконано інтроспекцію, створено baseline для існуючої
структури, змінено поле моделі `videos`, додано модель `playlists` та
застосовано міграцію через Prisma Migrate. Згенерований SQL і кінцевий
стан бази перевірено.

## Висновок

Було практично опрацьовано роботу Prisma ORM з існуючою PostgreSQL базою
даних. Отримано навички інтроспекції схеми, внесення змін у
`schema.prisma`, створення та застосування міграцій, аналізу SQL
міграції та перевірки результату через Prisma Studio.
