# Лабораторна робота №6
## Міграції схем за допомогою Prisma ORM

**Тема:** Food Delivery System — система доставки їжі з декількох ресторанів.

## 1. Мета роботи

Ознайомитися з Prisma ORM, підключити її до існуючої бази даних PostgreSQL, отримати структуру бази даних за допомогою інтроспекції, виконати зміни схеми через міграції та перевірити роботу Prisma Client.

## 2. Підключення та інтроспекція бази даних

Для роботи було використано наявну базу даних PostgreSQL з попередніх лабораторних робіт.

Було встановлено Prisma ORM, налаштовано підключення через змінну середовища `DATABASE_URL` у файлі `.env` та ініціалізовано проєкт.

За допомогою команди `npx prisma db pull` виконано інтроспекцію бази даних. Prisma отримала структуру існуючих таблиць і сформувала відповідні моделі у файлі `prisma/schema.prisma`.

У результаті було отримано 9 початкових моделей.

Файл `.env` додано до `.gitignore`, оскільки він містить дані для підключення до бази даних.

## 3. Виконання міграцій

Для демонстрації змін структури бази даних було виконано три міграції.

### 3.1. Додавання таблиці RestaurantReview

**До зміни:** таблиця для зберігання відгуків клієнтів про ресторани була відсутня.

**Після зміни:** створено таблицю `restaurantreview` з такими полями:
- `reviewid` — первинний ключ;
- `customerid` — ідентифікатор клієнта;
- `restaurantid` — ідентифікатор ресторану;
- `rating` — оцінка ресторану;
- `comment` — текст відгуку;
- `reviewdate` — дата створення відгуку.

Для зв'язку з таблицями `customer` та `restaurant` додано зовнішні ключі.

SQL міграції:

```sql
CREATE TABLE "restaurantreview" (
    "reviewid" SERIAL NOT NULL,
    "customerid" INTEGER NOT NULL,
    "restaurantid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "reviewdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "restaurantreview_pkey" PRIMARY KEY ("reviewid")
);

ALTER TABLE "restaurantreview"
ADD CONSTRAINT "restaurantreview_customerid_fkey"
FOREIGN KEY ("customerid") REFERENCES "customer"("customerid")
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE "restaurantreview"
ADD CONSTRAINT "restaurantreview_restaurantid_fkey"
FOREIGN KEY ("restaurantid") REFERENCES "restaurant"("restaurantid")
ON DELETE CASCADE ON UPDATE NO ACTION;
```

### 3.2. Додавання рейтингу ресторану

**До зміни:** модель `restaurant` не містила поля для зберігання рейтингу.

**Після зміни:** до моделі `restaurant` додано поле:

```prisma
rating Decimal? @db.Decimal(3, 2)
```

Поле є необов'язковим, тому ресторан може не мати рейтингу.

SQL міграції:

```sql
ALTER TABLE "restaurant"
ADD COLUMN "rating" DECIMAL(3, 2);
```

### 3.3. Видалення поля VehicleType

**До зміни:** модель `courier` містила поле:

```prisma
vehicletype String @db.VarChar(50)
```

**Після зміни:** поле `vehicletype` видалено з моделі `courier`.

SQL міграції:

```sql
ALTER TABLE "courier"
DROP COLUMN "vehicletype";
```

Інші поля таблиці `courier` залишилися без змін.

## 4. Застосування та перевірка міграцій

Для застосування створених міграцій використано команду:

```powershell
npx prisma migrate deploy
```

Після виконання змін було перевірено стан міграцій командою:

```powershell
npx prisma migrate status
```

Результат перевірки:

```text
4 migrations found in prisma/migrations
Database schema is up to date!
```

Усього враховано чотири міграції: початкову `0_init` та три міграції зі змінами структури бази даних.

## 5. Перевірка Prisma Client

Для перевірки роботи Prisma Client було створено файл `test-prisma.ts`.

Спочатку виконано запити для отримання списків ресторанів і клієнтів за допомогою `findMany()`.

Після цього перевірено додавання нового відгуку до таблиці `restaurantreview` за допомогою `create()` та отримання створеного запису за його ідентифікатором за допомогою `findUnique()`.

Результат додавання відгуку:

```text
reviewid: 1
customerid: 1
restaurantid: 1
rating: 5
comment: 'Test review from Prisma Client'
```

Створений запис успішно збережено в базі даних і отримано повторним запитом.

## 6. Висновок

Під час виконання лабораторної роботи було налаштовано Prisma ORM для роботи з існуючою базою даних PostgreSQL та виконано інтроспекцію її структури. За допомогою міграцій було додано таблицю відгуків ресторанів, створено поле рейтингу ресторану та видалено поле типу транспортного засобу кур'єра.

Також було перевірено застосування міграцій і роботу Prisma Client: отримання даних, додавання нового запису та пошук запису за ідентифікатором. Усі перевірки завершилися успішно.