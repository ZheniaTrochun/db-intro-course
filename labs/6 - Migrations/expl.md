- `npm init -y` створює файл package.json який конфігурує проєкт
- `npm install prisma --save-dev` завантажує бібліотеку прізма та додає її в файл конфігурації
- `npx prisma init --datasource-provider postgresql` налаштовує прізму в папці проєкту та створює папку prisma та файл .env


після цього у файл .env записуємо
`DATABASE_URL="postgresql://USER:PASSWORD@localhost:PORT/DB_NAME?schema=public"`
для під'єднання прізми до нашої бд

- `npx prisma db pull` зчитує таблиці з бд та перезаписує файл schema.prisma у який записуються таблиці 

- `mkdir -p prisma/migrations/0_init` створення каталогу для базової міграції
- `npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql` створює sql скрипт який описує створення таблиць з поточної бд і зберігає його як першу базову міграцію
- `npx prisma migrate resolve --applied 0_init` не виконує sql скрипт, але позначає його як виконаний
- `npx prisma migrate dev --name add_promocode_table` створює 1 міграцію з новою табличкою промокод та створює файл з sql скриптом який одразу виконується та у якому показані зміни від попередньої міграції у файлі schema.prisma

- `npx prisma migrate dev --name add_is_active_to_customer` те саме і для цієї 2 міграції. вона додає колонку isActive до таблиці Customer

# розгортання бд на іншому пк та створення 3 та 4 міграцій

- `cd ~/Desktop/labs/db-intro-course` перехід у папку
- `docker compose up -d` піднімає бд
- `docker compose exec -T postgres psql -U postgres -c "SELECT version();" ` тестовий запит до бд який повертає версію субд
- `docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE lab6;"` створює порожню бд
- `docker compose exec -T postgres psql -U postgres -d lab6 < backup_lab5.sql` записує в порожню бд вміст дампу

- ` git clone https://github.com/AriBlank/6labBD.git`клонує репозиторій з бд
- `cd 6labBD` перехід у репозиторій
- `npm install` встановлює бібліотеки для роботи проєкту
- `echo 'DATABASE_URL="postgresql://postgres:password123@localhost:5432/lab6?schema=public"' > .env` створення файлу .env та підключення через нього бд(вписується пароль до бд, локалхост та назву бд)
- `npx prisma generate` перетворює опис таблиць з файлу schema.prisma на ts код для запитів до бази. без цієї команди можна обійтись якщо наступна команда `npx prisma migrate dev` вона автоматично запускає `npx prisma generate`

- `npx prisma migrate resolve --applied 0_init` не виконує sql скрипт, але позначає його як виконаний
- `npx prisma migrate status` показує статус міграції
- `npx prisma migrate dev --name add_temp_column` створює 3 міграцію
- `npx prisma migrate dev --name remove_temp_column` створює 4 міграцію

- `npx prisma studio` після цієї команди термінал повертає посилання на локалхост з UI Prisma