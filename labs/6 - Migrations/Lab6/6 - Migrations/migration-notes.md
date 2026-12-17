1. Підключення Prisma до бази даних
Налаштовано підключення до бази даних PostgreSQL та виконано аналіз наявної схеми:

npx prisma db pull

2. Додавання таблиці comments (20261217105818_add_comments_table)
Додано таблицю comments (comment_id, order_id, rating, text, created_at) зі зв'язком order_id до orders.

npx prisma migrate dev --name add_comments_table

Після:
CREATE TABLE "comments" (
    "comment_id" SERIAL NOT NULL,
    "order_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "text" VARCHAR(500),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "comments_pkey" PRIMARY KEY ("comment_id")
);

3. Додавання поля birth_date (20261217105821_add_birth_date_to_customers)
Додано необов'язкове поле birth_date до таблиці customers.

npx prisma migrate dev --name add_birth_date_to_customers

До:
CREATE TABLE "customers" (
    "customer_id" SERIAL NOT NULL,
    "full_name" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,

    CONSTRAINT "customers_pkey" PRIMARY KEY ("customer_id")
);
Після:
ALTER TABLE "customers" ADD COLUMN "birth_date" DATE;

4. Видалення поля job_title (20261217105823_delete_job_title)
Видалено поле job_title з таблиці employees.

npx prisma migrate dev --name delete_job_title

Після:
ALTER TABLE "employees" DROP COLUMN "job_title";

5. Перевірка роботи Prisma Client
Згенеровано клієнт і запущено скрипт перевірки додавання коментаря та отримання замовлень із коментарями:

npx prisma generate
node test.js

Результат виконання: ![Результат запуску test.js](Screenshot.png)

6. Висновок
Під час лабораторної роботи я навчилася використовувати Prisma ORM для керування схемою бази даних PostgreSQL, створювати й застосовувати міграції та перевіряти роботу з даними через Prisma Client.
