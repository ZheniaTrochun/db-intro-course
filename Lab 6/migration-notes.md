# Лабораторна робота №6: Міграції схем за допомогою Prisma ORM

**Дисципліна:** Бази даних (КПІ)  
**Предметна область:** OpenCRM (Система управління взаємовідносинами з клієнтами)  
**Виконав:** Гладченко Віталій (група ІМ-54)  
**Команда проєкту:** Рубан Олексій, Гладченко Віталій, Симоненко Поліна, Грищенко Ілля

---

## 1. Мета роботи
- Підключення **Prisma ORM** до нормалізованої схеми PostgreSQL **OpenCRM** (з Лабораторної роботи №5) та інтроспекція існуючої структури БД (`npx prisma db pull`).
- Покроковий розвиток схеми бази даних через ізольовані версіоновані міграції (`npx prisma migrate dev`):
  1. Ініціалізація базової `3NF`-схеми.
  2. Додавання нової таблиці (`deal_notes`).
  3. Модифікація існуючої таблиці (`products`: додавання `is_active` та `description`).
  4. Видалення зайвого стовпця (`products.description`).
- Перевірка працездатності оновленої схеми за допомогою **Prisma Client** ([`verify.js`](verify.js)).

---

## 2. Ініціалізація та інтроспекція (кроки 1–2)

```bash
npm init -y
npm install prisma --save-dev
npm install @prisma/client
npx prisma init --datasource-provider postgresql
```

У файлі `.env` (шаблон наведено у [`.env.example`](.env.example)) задано рядок підключення `DATABASE_URL` до бази `opencrm`, після чого виконано аналіз поточної `3NF`-схеми з Лабораторної роботи №5:

```bash
npx prisma db pull
```

Базовий стан зафіксовано першою міграцією [`20261213182500_init_opencrm_3nf`](prisma/migrations/20261213182500_init_opencrm_3nf/migration.sql), яка описує 9 нормалізованих таблиць (`users`, `clients`, `client_contacts`, `products`, `deals`, `deal_products`, `tasks`, `audit_logs`, `audit_log_changes`) та 4 типи `ENUM`.

---

## 3. Історія міграцій схеми

### Міграція 1: `20261213182500_init_opencrm_3nf` (базова схема з ЛР №5)
- **Призначення:** Створення базового зліпка `3NF`-схеми OpenCRM у системі міграцій Prisma.
- **SQL-файл:** [`prisma/migrations/20261213182500_init_opencrm_3nf/migration.sql`](prisma/migrations/20261213182500_init_opencrm_3nf/migration.sql)

---

### Міграція 2: `20261213183000_add_deal_notes_table` (додавання нової таблиці)
- **Команда:** `npx prisma migrate dev --name add-deal-notes-table`
- **Що змінилося:** Додано модель `DealNote` (таблиця `deal_notes`) для збереження текстових коментарів менеджерів до угод воронки продажів.
- **До (`schema.prisma`):**
  Модель `Deal` мала зв'язки лише з `Client`, `User`, `DealProduct` та `Task`.
- **Після (`schema.prisma`):**
  ```prisma
  model DealNote {
    id        Int      @id @default(autoincrement())
    dealId    Int      @map("deal_id")
    authorId  Int      @map("author_id")
    content   String   @db.Text
    createdAt DateTime @default(now()) @map("created_at") @db.Timestamptz()

    deal      Deal     @relation(fields: [dealId], references: [id], onDelete: Cascade)
    author    User     @relation(fields: [authorId], references: [id], onDelete: Restrict)

    @@index([dealId], map: "idx_deal_notes_deal_id")
    @@index([authorId], map: "idx_deal_notes_author_id")
    @@map("deal_notes")
  }
  ```
- **Згенерований SQL:** [`prisma/migrations/20261213183000_add_deal_notes_table/migration.sql`](prisma/migrations/20261213183000_add_deal_notes_table/migration.sql)

---

### Міграція 3: `20261213183500_add_product_is_active_and_description` (зміна існуючої таблиці)
- **Команда:** `npx prisma migrate dev --name add-product-is-active-and-description`
- **Що змінилося:** До моделі `Product` додано логічний прапорець `isActive` (`is_active BOOLEAN NOT NULL DEFAULT true`) для архівування застарілих позицій без порушення посилальної цілісності в `deal_products`, а також тимчасове поле `description`.
- **До (`schema.prisma`):**
  ```prisma
  model Product {
    id           Int           @id @default(autoincrement())
    name         String        @unique @db.VarChar(255)
    basePrice    Decimal       @map("base_price") @db.Decimal(12, 2)
    dealProducts DealProduct[]

    @@map("products")
  }
  ```
- **Після (`schema.prisma`):**
  ```prisma
  model Product {
    id           Int           @id @default(autoincrement())
    name         String        @unique @db.VarChar(255)
    basePrice    Decimal       @map("base_price") @db.Decimal(12, 2)
    isActive     Boolean       @default(true) @map("is_active")
    description  String?       @db.Text
    dealProducts DealProduct[]

    @@map("products")
  }
  ```
- **Згенерований SQL:** [`prisma/migrations/20261213183500_add_product_is_active_and_description/migration.sql`](prisma/migrations/20261213183500_add_product_is_active_and_description/migration.sql)

---

### Міграція 4: `20261213184000_drop_product_description` (видалення стовпця)
- **Команда:** `npx prisma migrate dev --name drop-product-description`
- **Що змінилося:** Видалено надлишкове поле `description` з моделі `Product`, залишивши лише `isActive`.
- **До (`schema.prisma`):** `Product` містив `isActive` та `description String? @db.Text`.
- **Після (`schema.prisma`):** `description` видалено, актуальна версія збережена в [`prisma/schema.prisma`](prisma/schema.prisma).
- **Згенерований SQL:**
  ```sql
  -- AlterTable
  ALTER TABLE "products" DROP COLUMN "description";
  ```

---

## 4. Перевірка за допомогою Prisma Client

Для перевірки роботи оновленої схеми створено скрипт [`verify.js`](verify.js), який:
1. Вставляє запис у нову таблицю `deal_notes` (`prisma.dealNote.create`).
2. Вибирає активні товари за новим полем `isActive: true` (`prisma.product.findMany`).
3. Вибирає угоди разом із клієнтом, менеджером та пов'язаними нотатками (`prisma.deal.findMany({ include: { client: true, manager: ..., notes: true } })`).

Запуск перевірки після застосування міграцій до локального PostgreSQL:
```bash
npx prisma generate
node verify.js
```

---

## 5. Артефакти лабораторної роботи
- [`package.json`](package.json) — конфігурація проєкту та залежності (`prisma`, `@prisma/client`).
- [`.env.example`](.env.example) — шаблон рядка підключення `DATABASE_URL`.
- [`prisma/schema.prisma`](prisma/schema.prisma) — фінальна схема Prisma ORM після всіх міграцій.
- [`prisma/migrations/`](prisma/migrations/migration_lock.toml) — 4 ізольовані SQL-міграції та `migration_lock.toml`.
- [`verify.js`](verify.js) — тестовий скрипт перевірки запитів через `@prisma/client`.
- [`migration-notes.md`](migration-notes.md) — поточний звіт із документацією міграцій.
