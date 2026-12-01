# Лабораторна робота №6 - Міграції (Prisma ORM)

**Предметна область:** інтернет-магазин компютерних комплектуючих  
**Виконала:** Мосендз Белла  
**Група:** ІМ-о51
**Схема:** [`prisma/schema.prisma`](prisma/schema.prisma)  
**Міграції:** [`prisma/migrations/`](prisma/migrations)  

## Мета роботи

Навчитися змінювати структуру вже існуючої бази даних за допомогою міграцій Prisma ORM. Кожна зміна оформлюється окремою міграцією, тому видно всю історію змін схеми

## Підготовка

1. Створено node-проєкт і встановлено Prisma 6 (`prisma`, `@prisma/client`)
2. Командою `npx prisma init` створено `schema.prisma` і `.env`, в `.env` вказано підключення до бази з попередніх лабораторних
3. Командою `npx prisma db pull` Prisma прочитала існуючі таблиці і сама створила моделі в `schema.prisma`. `CHECK` обмеження Prisma не описує в схемі, але в базі вони залишились

## Список міграцій

| № | Папка | Що змінилось |
|---|---|---|
| 0 | `0_init` | Початковий стан бази (baseline) |
| 1 | `20261130233105_add_review_table` | Нова таблиця `review` |
| 2 | `20261130233513_add_review_rating_check` | Обмеження оцінки від 1 до 5 |
| 3 | `20261130234143_add_product_is_available` | Нова колонка `is_available` у `product` |
| 4 | `20261130234800_rename_review_comment` | Перейменування `comment` на `review_text` |
| 5 | `20261130235253_remove_costumer_phone` | Видалення колонки `phone` з `costumer` |

### 0. `0_init` - початковий стан

База вже існувала, а історії міграцій ще не було. Якщо одразу запустити `migrate dev`, Prisma запропонує скинути базу з усіма даними. Тому поточний стан записано як нульову міграцію і позначено як вже виконану

### 1. `add_review_table` - таблиця відгуків

Додано таблицю відгуків до товарів. Один товар може мати багато відгуків (звязок 1:N)

**До:** таблиці `review` не було

**Після:**

```prisma
model review {
  review_id  Int     @id @default(autoincrement())
  product_id Int
  rating     Int
  comment    String?
  product    product @relation(fields: [product_id], references: [product_id])
}
```

У модель `product` додано рядок `review review[]` - це зворотний бік звязку, в самій таблиці `product` нічого не змінилось

**SQL міграції:**

```sql
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "product_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

ALTER TABLE "review" ADD CONSTRAINT "review_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "product"("product_id") ON DELETE RESTRICT ON UPDATE CASCADE;

```

### 2. `add_review_rating_check` - обмеження оцінки

Prisma не вміє описувати `CHECK` у схемі, тому міграцію створено з `--create-only` і SQL дописано вручну:

```sql
ALTER TABLE "review" ADD CONSTRAINT "review_rating_check" CHECK ("rating" BETWEEN 1 AND 5);
```

**Перевірка:** вставка відгуку з оцінкою 7 повертає помилку `review_rating_check`

![Перевірка CHECK](report-screens/1.png)

### 3. `add_product_is_available` - доступність товару

**До:**

```prisma
  is_active      Boolean  @default(true)
```

**Після:**

```prisma
  is_active      Boolean  @default(true)
  is_available   Boolean  @default(true)
```

**SQL міграції:**

```sql
ALTER TABLE "product" ADD COLUMN "is_available" BOOLEAN NOT NULL DEFAULT true;
```

`DEFAULT true` потрібен, бо в таблиці вже є товари і без значення за замовчуванням їм нічого записати в нову колонку. `is_active` означає що товар є в каталозі, а `is_available` - що його можна замовити прямо зараз

![Нова колонка is_available](report-screens/2.png)

### 4. `rename_review_comment` - перейменування поля

**До:** `comment String?`  
**Після:** `review_text String?`

Prisma сприймає перейменування як видалення старого поля і додавання нового, тому згенерувала такий SQL:

```sql
ALTER TABLE "review" DROP COLUMN "comment",
ADD COLUMN     "review_text" TEXT;
```

Так текст відгуків був би втрачений. Тому міграцію створено з `--create-only`, а SQL замінено на:

```sql
ALTER TABLE "review" RENAME COLUMN "comment" TO "review_text";
```

Відгук «Чудовий товар» після міграції залишився на місці, змінилась тільки назва колонки

![До перейменування](report-screens/3-до.png)
![Після перейменування](report-screens/5-після.png)

### 5. `remove_costumer_phone` - видалення поля

**До:**

```prisma
  phone          String?   @db.VarChar(30)
```

**Після:** рядка немає

**SQL міграції:**

```sql
ALTER TABLE "costumer" DROP COLUMN "phone";
```

Поле необовязкове, а для звязку з покупцем вже є `email`, який обовязковий і унікальний. Видалення колонки незворотне, тому Prisma перед міграцією попередила про втрату даних

![До видалення](report-screens/6-до.png)
![Після видалення](report-screens/6-після.png)

## Перевірка через Prisma Studio

Через `npx prisma studio` додано новий відгук до товару і переглянуто відгуки товару через звязок `product` - `review`. Запити виконались без помилок

![Новий відгук](report-screens/7.png)
![Відгуки товару](report-screens/8.png)

Команда `npx prisma migrate status` показує, що всі міграції застосовані і схема бази збігається з ними

![Статус міграцій](report-screens/9.png)

## Висновок

У роботі існуючу базу підключено до Prisma і записано як початкову міграцію. Далі окремими міграціями додано таблицю `review` з обмеженням оцінки, нову колонку в `product`, перейменовано поле без втрати даних і видалено непотрібну колонку. Там, де Prisma не підтримує потрібну дію (`CHECK`) або робить її з втратою даних (перейменування), SQL міграції відредаговано вручну
