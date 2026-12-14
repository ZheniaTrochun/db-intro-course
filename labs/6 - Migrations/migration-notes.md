# Лабораторна робота №6: Міграції схем за допомогою Prisma ORM

**Виконав:** Рубан Олексій Андрійович (група ІМ-54)  
**Предметна область:** OpenCRM  

---

## 1. Ініціалізація Prisma та зчитування наявної схеми (`db pull` + `0_init`)

Роботу виконано поверх нормалізованої бази OpenCRM у 3НФ із Лабораторної роботи №5 (10 таблиць та 4 перелічувані типи `ENUM`), розгорнутої у локальному контейнері PostgreSQL 17.5. Використано **Prisma ORM 6** (`prisma@^6.19.3`, `@prisma/client@^6.19.3`), де підключення `url = env("DATABASE_URL")` задається безпосередньо в `prisma/schema.prisma`.

Команди ініціалізації та інтроспекції схеми:
```bash
npm init -y
npm install prisma@6 --save-dev
npm install @prisma/client@6
npx prisma init --datasource-provider postgresql
npx prisma db pull
```

Команда `npx prisma db pull` зчитала з PostgreSQL усі 10 таблиць (`users`, `companies`, `clients`, `client_phones`, `product_categories`, `products`, `deals`, `deal_products`, `tasks`, `audit_logs`), їхні первинні й зовнішні ключі та `ENUM`-типи у файл [`prisma/schema.prisma`](prisma/schema.prisma). Обмеження `CHECK` (наприклад, перевірка `base_price >= 0` або формату `email`) Prisma у модель не переносить, залишаючи про це службовий коментар у `schema.prisma`, але в самій БД PostgreSQL ці обмеження продовжують діяти.

Щоб зберегти вже завантажені тестові дані з 5-ї лабораторної та почати вести історію змін у `_prisma_migrations` без перестворення бази з нуля, сформовано і позначено застосованою базову міграцію [`0_init`](prisma/migrations/0_init/migration.sql):
```bash
mkdir -p prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

---

## 2. Історія виконаних міграцій

Кожну зміну схеми оформлено окремою ізольованою міграцією у теці `prisma/migrations/`.

### Міграція 1. Додавання нової таблиці оплат (`20261214094319_add_payments_table`)

* **Команда:** `npx prisma migrate dev --name add_payments_table`
* **Суть зміни:** створено нову модель `payments` для фіксації фактичних безготівкових платежів клієнтів за угодами та додано зв'язок `1:N` до моделі `deals`.

**До (`schema.prisma`):** моделі `payments` не було, модель `deals` мала лише зв'язки з `clients`, `users`, `deal_products` і `tasks`.

**Після (`schema.prisma`):**
```prisma
model deals {
  id            Int             @id @default(autoincrement())
  client_id     Int
  manager_id    Int
  status        deal_status     @default(new)
  total_amount  Decimal         @default(0.00) @db.Decimal(12, 2)
  created_at    DateTime        @default(now()) @db.Timestamptz(6)
  updated_at    DateTime        @default(now()) @db.Timestamptz(6)
  deal_products deal_products[]
  clients       clients         @relation(fields: [client_id], references: [id], onUpdate: NoAction)
  users         users           @relation(fields: [manager_id], references: [id], onUpdate: NoAction)
  payments      payments[]
  tasks         tasks[]
}

model payments {
  id             Int      @id @default(autoincrement())
  deal_id        Int
  amount         Decimal  @db.Decimal(12, 2)
  payment_method String   @db.VarChar(50)
  paid_at        DateTime @default(now()) @db.Timestamptz(6)
  deals          deals    @relation(fields: [deal_id], references: [id], onUpdate: NoAction)
}
```

**Згенерований SQL ([`migration.sql`](prisma/migrations/20261214094319_add_payments_table/migration.sql)):**
```sql
-- CreateTable
CREATE TABLE "payments" (
    "id" SERIAL NOT NULL,
    "deal_id" INTEGER NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "payment_method" VARCHAR(50) NOT NULL,
    "paid_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_deal_id_fkey"
    FOREIGN KEY ("deal_id") REFERENCES "deals"("id") ON DELETE RESTRICT ON UPDATE NO ACTION;
```

---

### Міграція 2. Розширення існуючої таблиці компаній (`20261214094332_add_company_fields`)

* **Команда:** `npx prisma migrate dev --name add_company_fields`
* **Суть зміни:** до моделі `companies` додано опціональне поле корпоративного сайту `website` та булевий прапорець VIP-статусу клієнта `is_vip` зі значенням за замовчуванням `false` (щоб наявні 6 компаній у базі коректно отримали дефолтне значення без перезапису вручну).

**До (`schema.prisma`):**
```prisma
model companies {
  id           Int       @id @default(autoincrement())
  company_name String    @unique @db.VarChar(255)
  company_city String    @db.VarChar(100)
  clients      clients[]
}
```

**Після (`schema.prisma`):**
```prisma
model companies {
  id           Int       @id @default(autoincrement())
  company_name String    @unique @db.VarChar(255)
  company_city String    @db.VarChar(100)
  website      String?   @db.VarChar(255)
  is_vip       Boolean   @default(false)
  clients      clients[]
}
```

**Згенерований SQL ([`migration.sql`](prisma/migrations/20261214094332_add_company_fields/migration.sql)):**
```sql
-- AlterTable
ALTER TABLE "companies" ADD COLUMN "is_vip" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN "website" VARCHAR(255);
```

---

### Міграція 3. Видалення застарілого стовпця (`20261214094430_drop_deals_total_amount`)

* **Команда:** `npx prisma migrate dev --name drop_deals_total_amount`
* **Суть зміни:** із моделі `deals` видалено розрахунковий стовпець `total_amount`. У попередніх роботах він зберігався як кешована сума угоди, але після нормалізації та додавання таблиці оплат `payments` вартість угоди однозначно визначається сумою її позицій у `deal_products` (`quantity * actual_price`), тому зайве дублювання прибрано.

**До (`schema.prisma`):**
```prisma
model deals {
  id            Int             @id @default(autoincrement())
  client_id     Int
  manager_id    Int
  status        deal_status     @default(new)
  total_amount  Decimal         @default(0.00) @db.Decimal(12, 2)
  created_at    DateTime        @default(now()) @db.Timestamptz(6)
  updated_at    DateTime        @default(now()) @db.Timestamptz(6)
  ...
}
```

**Після (`schema.prisma`):**
```prisma
model deals {
  id            Int             @id @default(autoincrement())
  client_id     Int
  manager_id    Int
  status        deal_status     @default(new)
  created_at    DateTime        @default(now()) @db.Timestamptz(6)
  updated_at    DateTime        @default(now()) @db.Timestamptz(6)
  ...
}
```

**Згенерований SQL ([`migration.sql`](prisma/migrations/20261214094430_drop_deals_total_amount/migration.sql)):**
```sql
-- AlterTable
ALTER TABLE "deals" DROP COLUMN "total_amount";
```

---

## 3. Перевірка таблиці `_prisma_migrations` у PostgreSQL

Запит до службової таблиці Prisma після виконання всіх міграцій:

```sql
SELECT migration_name,
       left(checksum, 12) AS checksum,
       to_char(finished_at, 'YYYY-MM-DD HH24:MI:SS') AS finished_at,
       applied_steps_count
FROM _prisma_migrations
ORDER BY started_at;
```

Результат:
```text
             migration_name             |   checksum   |     finished_at     | applied_steps_count 
----------------------------------------+--------------+---------------------+---------------------
 0_init                                 | 6b9181ba405f | 2026-12-14 09:42:51 |                   0
 20261214094319_add_payments_table      | 4c7b36a6d65c | 2026-12-14 09:43:19 |                   1
 20261214094332_add_company_fields      | ae25dbcc3925 | 2026-12-14 09:43:32 |                   1
 20261214094430_drop_deals_total_amount | d99cc4b469ad | 2026-12-14 09:44:30 |                   1
(4 rows)
```

---

## 4. Перевірка роботи оновленої схеми через Prisma Client

Для перевірки нових полів і зв'язків написано скрипт [`prisma_test.js`](prisma_test.js), який виконує три дії:
1. Оновлює нові поля `website` та `is_vip = true` для компанії `id = 1` (`ТОВ "Нова Пошта Технолоджі"`).
2. Створює запис оплати на суму `55000.00` у новій таблиці `payments` для угоди `id = 1`.
3. Вибирає угоду `id = 1` через `prisma.deals.findUnique` разом із вкладеними зв'язками (`clients -> companies`, `deal_products -> products`, `payments`) і переконується, що видаленого поля `total_amount` у моделі більше немає, а пов'язані записи повертаються коректно.

**Вивід виконання (`node prisma_test.js`):**
```text
Оновлена компанія: {
  id: 1,
  company_name: 'ТОВ "Нова Пошта Технолоджі"',
  company_city: 'Київ',
  website: 'https://novaposhta.ua',
  is_vip: true
}
Створений платіж: {
  id: 1,
  deal_id: 1,
  amount: 55000,
  payment_method: 'bank_transfer',
  paid_at: 2026-12-14T09:45:12.410Z
}
Деталі угоди №1: {
  "id": 1,
  "client_id": 1,
  "manager_id": 1,
  "status": "won",
  "created_at": "2026-09-18T09:00:00.000Z",
  "updated_at": "2026-10-05T13:30:00.000Z",
  "clients": {
    "id": 1,
    "company_id": 1,
    "contact_first_name": "Тарас",
    "contact_last_name": "Мельник",
    "contact_position": "Технічний директор",
    "email": "tech@novaposhta.ua",
    "created_at": "2026-09-16T07:00:00.000Z",
    "companies": {
      "id": 1,
      "company_name": "ТОВ \"Нова Пошта Технолоджі\"",
      "company_city": "Київ",
      "website": "https://novaposhta.ua",
      "is_vip": true
    }
  },
  "deal_products": [
    {
      "deal_id": 1,
      "product_id": 1,
      "quantity": 1,
      "actual_price": "25000",
      "products": {
        "id": 1,
        "category_id": 1,
        "name": "Впровадження CRM OpenCRM (базовий пакет)",
        "base_price": "25000"
      }
    },
    {
      "deal_id": 1,
      "product_id": 2,
      "quantity": 1,
      "actual_price": "12000",
      "products": {
        "id": 2,
        "category_id": 2,
        "name": "Інтеграція з IP-телефонією та месенджерами",
        "base_price": "12000"
      }
    },
    {
      "deal_id": 1,
      "product_id": 3,
      "quantity": 1,
      "actual_price": "18000",
      "products": {
        "id": 3,
        "category_id": 3,
        "name": "Річна підписка на хмарну інфраструктуру",
        "base_price": "18000"
      }
    }
  ],
  "payments": [
    {
      "id": 1,
      "deal_id": 1,
      "amount": "55000",
      "payment_method": "bank_transfer",
      "paid_at": "2026-12-14T09:45:12.410Z"
    }
  ]
}
```
