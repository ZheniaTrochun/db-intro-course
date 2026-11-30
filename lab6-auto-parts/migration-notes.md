# Лабораторна робота №6 — Міграції схем за допомогою Prisma ORM

Биченко Роман В'ячеславович, ІМ-54

Предмет: Бази даних

## Мета роботи

Навчитися підключати Prisma до існуючої бази PostgreSQL, отримувати її структуру та змінювати таблиці за допомогою окремих міграцій. Для прикладу використано базу магазину автозапчастин з лабораторної №5.

## 1. Початкова база та налаштування Prisma

Фінальну схему `norm_final` з `auto_parts_lab5` скопійовано через `pg_dump` до окремої бази `auto_parts_lab6`. Так попередня лабораторна залишається незмінною. Початкова схема містить 7 таблиць та 46 записів. Товарів — 10, успішних оплат — на 8350 грн.

Використано `npm init -y`, Prisma 6.19.3 та `prisma init` з провайдером PostgreSQL. Після налаштування `DATABASE_URL` виконано `prisma db pull`, `prisma validate` і `prisma generate`. Prisma отримала 7 моделей. Вона повідомила, що 8 обмежень CHECK не відображаються повністю в Prisma-схемі; ці обмеження залишаються на рівні PostgreSQL.

![Початкова база](screenshots/01-initial-database.png)

![Інтроспекція Prisma](screenshots/02-prisma-introspection.png)

## 2. Початкова міграція — 0_init

До: таблиці вже існують, але історії Prisma Migrate ще немає.

Після: у `prisma/migrations/0_init/migration.sql` збережено SQL початкової структури. До нього додано 8 обмежень CHECK, отриманих з `pg_constraint`. Наприклад, початкова схема не дозволяє від'ємний залишок або ціну, меншу чи рівну нулю.

```sql
ALTER TABLE products ADD CONSTRAINT products_price_check CHECK (price > 0);
ALTER TABLE products ADD CONSTRAINT products_stock_quantity_check CHECK (stock_quantity >= 0);
```

Фрагмент показує зміст обмежень; точний згенерований SQL міститься у файлі міграції.

```powershell
npx.cmd prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script --output prisma/migrations/0_init/migration.sql
npx.cmd prisma migrate resolve --applied 0_init
```

Оскільки таблиці вже існували, початкову міграцію позначено як застосовану. Повторне створення таблиць не виконувалося.

![Baseline](screenshots/03-baseline.png)

## 3. Міграція 20261130043834_add_product_details

Потрібно було винести детальний опис товару в окрему таблицю. Спочатку додано лише нову таблицю, старе поле ще залишається на місці.

До: у `products` було поле `description String?`, таблиці `product_details` не існувало.

Після: у `products` додано зворотний зв'язок `product_details product_details?`, а також модель:

```prisma
model product_details {
  product_id  Int      @id
  description String?
  products    products @relation(fields: [product_id], references: [product_id], onDelete: Cascade, onUpdate: NoAction)
}
```

`product_id` є одночасно первинним і зовнішнім ключем. Один товар може мати не більше одного запису з описом. При видаленні товару його опис також видаляється.

```powershell
npx.cmd prisma migrate dev --name add-product-details
```

![Додавання таблиці](screenshots/04-add-product-details.png)

## 4. Міграція 20261130044034_add_product_active

До: таблиця `products` не мала ознаки активності.

Після: у моделі з'явилося нове поле:

```prisma
is_active Boolean @default(true)
```

Еквівалентна зміна SQL:

```sql
ALTER TABLE "products" ADD COLUMN "is_active" BOOLEAN NOT NULL DEFAULT true;
```

Це дає можливість приховати товар з каталогу за допомогою фільтра `is_active`, не видаляючи його історію замовлень. У всіх 10 наявних товарів значення стало `true`.

```powershell
npx.cmd prisma migrate dev --name add-product-active
```

![Додавання поля](screenshots/05-add-product-active.png)

## 5. Міграція 20261130044301_move_product_description

До: поле `description String?` існувало у моделі `products` і в новій моделі `product_details`.

Після: поле видалено тільки з `products`. У `product_details` воно залишилося, туди перенесено всі початкові описи.

```sql
BEGIN;

INSERT INTO "product_details" ("product_id", "description")
SELECT "product_id", "description"
FROM "products";

ALTER TABLE "products" DROP COLUMN "description";

COMMIT;
```

Спочатку копіюються дані, потім видаляється старий стовпець. Транзакція потрібна для атомарності цих двох операцій.

### Проблема під час виконання

Під час повторного запуску `migrate dev --create-only` Prisma застосувала раніше створену незастосовану міграцію. Після редагування її SQL з'явилося повідомлення про зміну вже застосованої міграції. Prisma запропонувала скинути схему. Я не запускав reset, щоб не втратити дані.

Для виправлення створено нову базу `auto_parts_lab6_recovery`, відновлено початкову схему з лабораторної №5, змінено локальний `DATABASE_URL` і зареєстровано `0_init`. Потім `prisma migrate deploy` послідовно застосувала три міграції з виправленим SQL. Стару базу залишено окремо. Історію міграцій вручну не змінювали.

![Успішне відновлення](screenshots/06-migration-recovery.png)

Порівняння описів з початковою базою через PowerShell `Compare-Object` не показало відмінностей. В обох наборах було по 10 записів. Запит до `information_schema.columns` повернув 0 для старого поля `products.description`.

![Порівняння описів](screenshots/06-description-comparison.png)

![Перевірка видалення поля](screenshots/06-move-product-description.png)

## 6. Перевірка через Prisma Client

Для тестування використано `test-client.js`. Скрипт підключається до тестової бази і отримує товари з описами:

```javascript
const products = await prisma.products.findMany({
    include: { product_details: true },
    orderBy: { product_id: 'asc' }
});
```

Додавання товару з пов'язаним описом відбувається в транзакції:

```javascript
const item = await tx.products.create({
    data: {
        category_id: 1,
        supplier_id: 1,
        name: 'Lab 6 test filter',
        sku: 'LAB6-TEST',
        price: 450,
        stock_quantity: 3,
        product_details: { create: { description: 'Temporary test description' } }
    },
    include: { product_details: true }
});
```

| № | Перевірка | Результат |
|---|---|---|
| 1 | Отримання 10 товарів та пов'язаних описів | PASS |
| 2 | Створення товару та опису, is_active = true | PASS |
| 3 | Отримання створеного опису через findUnique | PASS |
| 4 | Зміна is_active на false | PASS |
| 5 | Видалення товару та каскадне видалення опису | PASS |
| 6 | Відновлення кількості товарів та описів після тесту | PASS |

Тестовий товар видаляється в тій самій транзакції, в якій створений. При помилці транзакція відкочується. Автоматичний ідентифікатор може збільшуватися, але початкові товари не змінюються.

![Результат Prisma Client](screenshots/07-prisma-client.png)

## 7. Перевірка SQL та Prisma Studio

Запуск `verification.sql` у PostgreSQL дав 18/18 PASS. Перевірено кількість таблиць і записів, завершені міграції, активність товарів, відсутність старого поля і тестового товару, наявність описів, суму оплат, історичну ціну та обмеження.

| Таблиця | До | Після |
|---|---:|---:|
| customers | 5 | 5 |
| categories | 5 | 5 |
| suppliers | 5 | 5 |
| products | 10 | 10 |
| orders | 5 | 5 |
| order_items | 10 | 10 |
| payments | 6 | 6 |
| product_details | — | 10 |
| Разом бізнес-записів | 46 | 56 |

Додаткові 10 записів — перенесені описи, а не нові товари. Службова таблиця `_prisma_migrations` не входить до 8 бізнес-таблиць. Усі 4 міграції завершені, 8 початкових CHECK збережено за перевіркою каталогу PostgreSQL. Сума успішних оплат — 8350 грн, історична ціна фільтра — 400 грн, поточна — 500 грн.

![SQL перевірки](screenshots/08-verification.png)

У Prisma Studio переглянуто `products` та `product_details`. Видно нову ознаку активності й усі 10 перенесених описів.

![Products](screenshots/09-studio-products.png)

![Product details](screenshots/10-studio-product-details.png)

## 8. Висновок

Під час роботи я ознайомився з Prisma ORM та послідовною зміною структури бази. Створено початкову міграцію та три окремі зміни. На практиці побачив, чому не можна редагувати вже застосовані міграції і чому варто переносити дані перед видаленням стовпця. У фінальній базі є 8 бізнес-таблиць, 10 товарів та 10 описів. Усі 6 перевірок Prisma Client і 18 SQL-перевірок пройшли успішно. Порівняння підтвердило збереження описів, а контрольні запити — збереження кількості початкових записів та вибраних бізнес-значень. Це не повне порівняння всіх полів усіх таблиць.

Для підготовки коду та документації використано допомогу ШІ. Локальні команди, тестування і скриншоти виконано студентом. Порядок запуску наведено в README.md.

Умова: https://github.com/ZheniaTrochun/db-intro-course/blob/master/labs/6%20-%20Migrations/lab_6.md

## 9. Повторне тестування міграцій

Для додаткової перевірки створено окрему базу `auto_parts_lab6_replay`. Початкову структуру відновлено з SQL-файлу міграції `0_init`, після чого завантажено початкові дані та застосовано наступні міграції.

Усі 4 міграції успішно зареєстровано. Повторно пройдено 6/6 тестів Prisma Client та 18/18 перевірок PostgreSQL. Це підтвердило, що базу можна відтворити за наведеною в README інструкцією.

![Повторне тестування міграцій](screenshots/11-migration-replay.png)