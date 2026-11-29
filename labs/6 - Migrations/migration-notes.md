# Лабораторна робота №6. Міграції схеми з Prisma ORM

**Тема:** інтернет-магазин.

**Група ІМ-51:** Брижниченко Злата Володимирівна, Дмитрієнко Вікторія Андріївна, Бескровна Олександра Вікторівна.

## Що зроблено

Інтроспектували нормалізовану схему ЛР №5 командою `prisma db pull`. Зафіксували її як базову міграцію, потім окремо додали таблицю `category_details`, додали прапорець публікації `product.is_active` і перенесли описи категорій із `category.description` до нової таблиці. Старий стовпець видалено після перевірки перенесення даних. Повторний запуск застосування не виконує вже записані міграції заново.

## Запуск з порожньої бази

Потрібні Node.js 22 або 24 та локальний PostgreSQL. У pgAdmin створіть окрему порожню базу **lab6_migrations**. Виконуйте всі команди нижче в терміналі VS Code **з каталогу `labs/6 - Migrations`**.

1. Встановіть версії залежностей із `package-lock.json` і скопіюйте шаблон підключення:

   ```powershell
   npm ci
   Copy-Item .env.example .env
   ```

   У локальному `.env` замініть `PASSWORD` на пароль свого PostgreSQL; за потреби змініть логін і порт. Спеціальні символи логіна або пароля у URL потрібно закодувати, наприклад `@` → `%40`. Файл `.env` із паролем і `node_modules` не додаються в Git.

2. Відтворіть схему ЛР №5, завантажте її тестові дані й зареєструйте baseline:

   ```powershell
   npx prisma db execute --file prisma/migrations/0_lab5_baseline/migration.sql --schema prisma/schema.prisma
   npx prisma db execute --file prisma/seed-lab5.sql --schema prisma/schema.prisma
   npx prisma migrate resolve --applied 0_lab5_baseline
   ```

   Порядок важливий: `seed-lab5.sql` містить `category.description`, тому він запускається **до** третьої міграції. Крок 2 виконується лише раз. Якщо у вас уже є **окрема копія** ЛР №5 із тією самою схемою й тестовими даними, яка ще не використовувала Prisma Migrate, пропустіть дві команди `db execute` і виконайте тільки `migrate resolve`. `resolve` записує baseline як застосований, без повторного створення таблиць.

3. Застосуйте готові міграції, перевірте стан, згенеруйте клієнт і запустіть перевірку:

   ```powershell
   npx prisma migrate deploy
   npx prisma migrate status
   npx prisma generate
   npm run verify
   ```

   `migrate status` має показати 4 міграції (baseline плюс три зміни) і повідомлення `Database schema is up to date!`. Застосовані файли міграцій не редагуємо: наступна зміна отримує нову міграцію.

## Історія міграцій

### 0. Початкова схема ЛР №5

Файл: [0_lab5_baseline](./prisma/migrations/0_lab5_baseline/migration.sql). До інтроспекції визначено лише підключення; після `db pull` у `schema.prisma` з’явилися 8 моделей: `address`, `category`, `customer`, `order_item`, `orders`, `payment`, `product`, `review`.

```sql
-- Існуючий зв’язок ЛР №5, відображений у моделі orders:
FOREIGN KEY (address_id) REFERENCES address (address_id)
```

Baseline містить DDL ЛР №5. Він зберігає початкові `CHECK` і `GENERATED ALWAYS AS IDENTITY`, хоча Prisma Schema Language не відображає всі деталі цих обмежень. Попередження під час `db pull` про `CHECK` не означає, що PostgreSQL їх видалив. Початковий `schema.prisma` є в першому коміті.

### 1. Додано таблицю category_details

Файл: [add_category_details](./prisma/migrations/20261129152639_add_category_details/migration.sql). До: у `category` був тільки власний `description`. Після: є окрема таблиця для необов’язкового опису. Старий стовпець ще існує до перенесення даних.

```prisma
// Додали до category:
details category_details?

model category_details {
  category_id Int      @id
  description String
  category    category @relation(fields: [category_id], references: [category_id], onDelete: Cascade, onUpdate: NoAction, map: "fk_category_details_category")
}
```

`category_id` є і PK, і FK, тому для категорії можливий щонайбільше один опис, а деталі не існують без категорії.

### 2. Додано product.is_active

Файл: [add_product_is_active](./prisma/migrations/20261129153103_add_product_is_active/migration.sql). До: товар можна було характеризувати залишком `stock_qty`, але не станом публікації. Після: можна приховувати товар незалежно від залишку.

```prisma
// У моделі product:
is_active Boolean @default(true)
```

У PostgreSQL це `BOOLEAN NOT NULL DEFAULT true`. Усі сім початкових товарів мають `true`.

### 3. Перенесено описи й видалено category.description

Файл: [move_category_description](./prisma/migrations/20261129171940_move_category_description/migration.sql). До: `description String?` у моделі `category`. Після: `category` отримує опис через поле зв’язку `details`. За відсутності опису пов’язаного рядка немає.

```sql
-- Основні дії в порядку виконання:
INSERT INTO "category_details" ("category_id", "description")
SELECT "category_id", "description"
FROM "category"
WHERE "description" IS NOT NULL
ON CONFLICT ("category_id") DO NOTHING;

-- Після перевірки, що описи збігаються:
ALTER TABLE "category" DROP COLUMN "description";
```

Міграція виконується однією транзакцією. Якщо в новій таблиці вже записано інший опис для тієї самої категорії, міграція поверне помилку до видалення стовпця, а зміни відкотяться.

Дві перші зміни згенеровано через `prisma migrate dev --name ... --create-only` і застосовано через `prisma migrate dev`. Для третьої через `prisma migrate diff` отримано DDL різниці між моделями до й після. До першого застосування SQL доповнено перенесенням даних і перевіркою; зміна застосована через `prisma migrate dev`. Для відтворення вже готової історії використовуйте команди з розділу запуску.

## Як перевірити результат

[`verify.cjs`](./verify.cjs) через Prisma Client перевіряє **вміст усіх чотирьох перенесених описів**, зчитує початкові прапорці товарів, додає тестовий опис для категорії без опису, читає його через зв’язок і змінює стан публікації товару. Демонстраційні зміни виконуються в транзакції та відкочуються, тому перевірку можна повторити.

Очікуваний вивід:

```text
Перенесено описів без втрати даних: 4
Товарів із is_active = true: 7
Створення і читання через Prisma Client: Накопичувачі — Тестовий опис ЛР №6
Оновлення товару SSD 500 GB: is_active = false
Тестові зміни відкотилися. Перевірка пройшла.
```

Додаткова перевірка у pgAdmin:

```sql
SELECT migration_name,
       finished_at IS NOT NULL AND rolled_back_at IS NULL AS applied
FROM "_prisma_migrations"
ORDER BY migration_name;

SELECT c.name, d.description
FROM category AS c
LEFT JOIN category_details AS d USING (category_id)
ORDER BY c.category_id;

SELECT column_name
FROM information_schema.columns
WHERE table_schema = 'public'
  AND ((table_name = 'category' AND column_name = 'description')
    OR (table_name = 'product' AND column_name = 'is_active'));
```

Перший запит повертає чотири рядки з `applied = true`. Другий повертає п’ять категорій: чотири з початковими описами та «Накопичувачі» з `NULL`. Останній повертає тільки `is_active`: `category.description` вже видалено.

## Результат перевірки

Підготовлений комплект перевірено на PostgreSQL через Prisma CLI і Prisma Client. Перевірено перенесення з копії ЛР №5 та відтворення з порожньої бази за наведеним порядком. Повторне застосування не мало нових міграцій, а повторний запуск скрипта перевірки пройшов після відкату тестових змін.