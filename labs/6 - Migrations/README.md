# Лабораторна робота №6: Міграції схеми бази даних (Prisma ORM)

## Мета роботи
Освоїти інструменти версіонування та еволюції схеми реляційної бази даних PostgreSQL за допомогою **Prisma ORM (v6.6.0)**: виконати інтроспекцію існуючої бази даних (`lab5_normalization`), зафіксувати базовий стан (*baseline*) та послідовно застосувати три міграції змін схеми.

---

## 1. Налаштування середовища та інтроспекція (Baseline)
1. Ініціалізовано Node.js-проєкт та встановлено пакети `prisma@6.6.0` і `@prisma/client@6.6.0`.
2. Налаштовано підключення до PostgreSQL (контейнер Docker `postgres:17.5-alpine`, база `lab5_normalization`) через змінну `DATABASE_URL` у файлі `.env`.
3. Виконано інтроспекцію 13 нормалізованих таблиць із 5-ї лабораторної роботи:
   ```bash
   npx prisma db pull
   ```
4. Створено базову міграцію **`0_init`** та позначено її як застосовану, щоб зберегти наявні дані в таблицях без скидання бази:
   ```bash
   npx prisma migrate resolve --applied 0_init
   ```

---

## 2. Послідовність виконаних міграцій

### Міграція 1: Створення нової таблиці (`add_course_reviews`)
* **Зміни у `schema.prisma`:** додано модель `course_reviews` (поля `review_id`, `rating`, `comment`, `created_at`, зовнішні ключі `student_id` та `course_id` із каскадним видаленням `onDelete: Cascade` та унікальним індексом `@@unique([student_id, course_id])`).
* **Згенерований SQL (`prisma/migrations/20261130150000_add_course_reviews/migration.sql`):**
  ```sql
  CREATE TABLE "course_reviews" (
      "review_id" SERIAL NOT NULL,
      "rating" INTEGER NOT NULL,
      "comment" TEXT,
      "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
      "student_id" INTEGER NOT NULL,
      "course_id" INTEGER NOT NULL,
      CONSTRAINT "course_reviews_pkey" PRIMARY KEY ("review_id")
  );

  CREATE UNIQUE INDEX "unique_student_course_review" ON "course_reviews"("student_id", "course_id");

  ALTER TABLE "course_reviews" ADD CONSTRAINT "course_reviews_student_id_fkey"
      FOREIGN KEY ("student_id") REFERENCES "students"("student_id") ON DELETE CASCADE ON UPDATE CASCADE;

  ALTER TABLE "course_reviews" ADD CONSTRAINT "course_reviews_course_id_fkey"
      FOREIGN KEY ("course_id") REFERENCES "courses"("course_id") ON DELETE CASCADE ON UPDATE CASCADE;
  ```

### Міграція 2: Додавання стовпця до існуючої таблиці (`add_student_is_budget`)
* **Зміни у `schema.prisma`:** у модель `students` додано поле `is_budget Boolean @default(true)` для позначення бюджетної форми навчання.
* **Згенерований SQL (`prisma/migrations/20261130152500_add_student_is_budget/migration.sql`):**
  ```sql
  ALTER TABLE "students" ADD COLUMN "is_budget" BOOLEAN NOT NULL DEFAULT true;
  ```

### Міграція 3: Видалення стовпця (`drop_student_middle_name`)
* **Зміни у `schema.prisma`:** з моделі `students` видалено необов'язкове поле `middle_name`.
* **Згенерований SQL (`prisma/migrations/20261130153000_drop_student_middle_name/migration.sql`):**
  ```sql
  ALTER TABLE "students" DROP COLUMN "middle_name";
  ```

---

## 3. Перевірка стану міграцій та Prisma Client
Після кожної міграції виконано генерацію клієнта (`npx prisma generate`) та перевірку історії застосованих змін (`npx prisma migrate status`):
* `0_init` — застосовано (*baseline*)
* `20261130150000_add_course_reviews` — застосовано
* `20261130152500_add_student_is_budget` — застосовано
* `20261130153000_drop_student_middle_name` — застосовано

Таблиця `_prisma_migrations` у базі даних та папка `prisma/migrations` повністю синхронізовані (`Database schema is up to date!`), а робота оновленого типізованого клієнта перевірена скриптом `test_prisma.js` (читання поля `is_budget`, відсутність `middle_name` та запис у таблицю `course_reviews`).

---

## Висновки
У ході лабораторної роботи було налаштовано декларативне керування схемою бази даних за допомогою Prisma ORM. Використання підходу *baseline* дозволило безпечно підключити систему міграцій до вже заповненої бази даних без втрати записів, а послідовні міграції забезпечили відтворювану історію змін структури БД (створення таблиці зі зв'язками, додавання та видалення колонок) із синхронним оновленням типізованого `PrismaClient`.