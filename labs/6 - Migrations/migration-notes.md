# Лабораторна робота 6 — Міграції схеми за допомогою Prisma ORM

## 1. Початкова схема

Для роботи використовується кіно-база даних із лабораторної роботи 5. Початкова схема містить 10 таблиць:

- HALL, SEAT, CLIENT, MOVIE;
- GENRE, MOVIE_GENRE, SCREENING;
- ORDER, TICKET, PAYMENT.

Файл prisma/schema.initial.prisma зберігає початковий опис цих таблиць. Файл prisma/schema.prisma містить кінцеву схему після всіх змін лабораторної роботи.

Назви таблиць і колонок залишені такими, як у Lab 5. Зокрема, таблиця замовлень має назву ORDER, тому в Prisma для неї використано @@map("ORDER").

PostgreSQL CHECK-обмеження з Lab 5 збережені в базовій SQL-міграції. Prisma Schema Language не має окремого синтаксису для довільних CHECK-обмежень, тому вони залишаються на рівні SQL.

## 2. Базова міграція — 0_init

Папка prisma/migrations/0_init описує початкову схему з Lab 5. Вона потрібна для історії міграцій Prisma, але в існуючій базі таблиці вже створені лабораторною роботою 5.

Тому наявну базу не потрібно створювати заново. Базова міграція реєструється як уже застосована:

~~~bash
npx prisma migrate resolve --applied 0_init
~~~

Ця команда позначає міграцію як застосовану та не виконує SQL з 0_init. Не запускайте migrate reset для бази з попередніх лабораторних — ця команда може видалити дані.

## 3. Міграція add_movie_review

### До зміни

У схемі були таблиці CLIENT і MOVIE, але не було окремого місця для оцінок та відгуків клієнтів.

### Після зміни

Додано таблицю movie_review:

- reviewid — первинний ключ;
- clientid — зовнішній ключ на CLIENT;
- movieid — зовнішній ключ на MOVIE;
- rating — оцінка від 1 до 5;
- comment — необов'язковий текст відгуку;
- reviewdate — дата створення, за замовчуванням поточний час.

Для пари clientid + movieid встановлено UNIQUE, щоб один клієнт не створював кілька відгуків на той самий фільм.

Основна частина SQL:

~~~sql
CREATE TABLE "movie_review" (
    "reviewid" SERIAL NOT NULL,
    "clientid" INTEGER NOT NULL,
    "movieid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" VARCHAR(500),
    "reviewdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "movie_review_pkey" PRIMARY KEY ("reviewid"),
    CONSTRAINT "movie_review_rating_check" CHECK ("rating" BETWEEN 1 AND 5)
);
~~~

Після створення таблиці додаються зовнішні ключі на CLIENT та MOVIE. Зв'язок між клієнтами й відгуками та між фільмами й відгуками має тип 1:N.

## 4. Міграція add_movie_description

### До зміни

У таблиці MOVIE були назва, рік випуску та базова ціна. Окремого поля для короткого опису фільму не було.

### Після зміни

Додано необов'язкове поле description типу VARCHAR(500). Воно може містити короткий опис фільму або залишатися NULL.

~~~sql
ALTER TABLE "movie"
    ADD COLUMN "description" VARCHAR(500);
~~~

Поле зроблено необов'язковим, тому наявні рядки MOVIE не потребують оновлення.

## 5. Міграція drop_movie_description

Щоб окремо показати видалення колонки, description видаляється наступною міграцією.

~~~sql
ALTER TABLE "movie"
    DROP COLUMN "description";
~~~

У кінцевому файлі schema.prisma поле description відсутнє. Таким чином, кінцевий стан схеми відповідає останній міграції.

## 6. Перевірка через Prisma Client

Скрипт test-review.js:

1. знаходить перший запис у CLIENT та MOVIE;
2. створює відгук для цієї пари або оновлює вже наявний;
3. отримує відгуки разом із пов'язаними даними клієнта та фільму.

Використання upsert дозволяє запускати скрипт повторно без дублювання відгуку для тієї самої пари клієнт/фільм.

## 7. Як запустити

Відкрийте термінал у папці labs/6 - Migrations.

1. Встановіть залежності:

~~~bash
npm install
~~~

2. Створіть локальний файл .env на основі .env.example. У DATABASE_URL вкажіть адресу саме тієї бази PostgreSQL, у якій виконувалася Lab 5. Для Docker-підключення з комп'ютера зазвичай використовується localhost і порт 5432; назву бази потрібно вказати ту, яку ви створювали для Lab 5.

У PowerShell:

~~~powershell
Copy-Item .env.example .env
~~~

3. Перевірте конфігурацію та згенеруйте Prisma Client:

~~~bash
npx prisma validate
npx prisma generate
~~~

4. Зареєструйте базову міграцію як уже застосовану, а потім застосуйте три наступні міграції:

~~~bash
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
~~~

Команди з цього пункту розраховані на базу Lab 5, у якій початкові 10 таблиць уже існують, але ще немає таблиці _prisma_migrations. Якщо ви вже реєстрували міграції Prisma у цій базі, спочатку перевірте її стан через npx prisma migrate status і не реєструйте 0_init повторно.

5. Перевірте додавання та читання відгуків:

~~~bash
npm run test:review
~~~

Також можна відкрити Prisma Studio:

~~~bash
npx prisma studio
~~~

Файл .env не додавайте до Git. У репозиторій потрібно додавати .env.example, prisma/schema.prisma, prisma/schema.initial.prisma та всю папку prisma/migrations.

## 8. Підсумок

У роботі збережено початкову схему кінотеатру та підготовлено історію її змін:

1. Додано нову таблицю MOVIE_REVIEW зі зв'язками на CLIENT та MOVIE.
2. Додано необов'язкову колонку DESCRIPTION до MOVIE.
3. Видалено DESCRIPTION окремою міграцією.

Для перевірки створено скрипт на Prisma Client, який записує відгук і читає його разом із пов'язаними даними.
