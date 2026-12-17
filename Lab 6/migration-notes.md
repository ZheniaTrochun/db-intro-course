# Лабораторна робота №6: Міграції схем за допомогою Prisma ORM

**Дисципліна:** Бази даних  
**Предметна область:** Система обліку клієнтів та угод OpenCRM (схема у 3НФ після Лабораторної роботи №5)  
**Виконала:** Симоненко Поліна, група ІМ-54  

---

## 1. Ініціалізація Prisma та зчитування схеми з PostgreSQL

```bash
npm init -y
npm install prisma @prisma/client --save-dev
npx prisma init --datasource-provider postgresql
```

У `.env` вказано підключення до бази PostgreSQL:
```env
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/crm_db?schema=public"
```

Зчитано поточну схему БД у `prisma/schema.prisma`:
```bash
npx prisma db pull
```

Для фіксації стартового стану схеми (8 таблиць у 3НФ із Лабораторної роботи №5) створено та позначено застосованою базову міграцію [`0_init`](prisma/migrations/0_init/migration.sql):
```bash
mkdir -p prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

---

## 2. Історія міграцій схеми

### Міграція 1: Додавання нової таблиці (`20261216224648_add_deal_comments_table`)
* **Зміна:** створено модель `DealComment` (таблиця `deal_comments`) зі зв'язком `1:N` до `deals` (`onDelete: Cascade`).
* **Команда:** `npx prisma migrate dev --name add_deal_comments_table`
* **Модель у `prisma/schema.prisma` (Після):**
  ```prisma
  model DealComment {
    id         Int      @id @default(autoincrement())
    comment    String
    created_at DateTime @default(now()) @db.Timestamptz(6)
    deal_id    Int
    deal       deals    @relation(fields: [deal_id], references: [id], onDelete: Cascade)

    @@map("deal_comments")
  }
  ```
* **SQL-скрипт міграції (`add_deal_comments_table`):**
  ```sql
  -- CreateTable
  CREATE TABLE "deal_comments" (
      "id" SERIAL NOT NULL,
      "comment" TEXT NOT NULL,
      "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
      "deal_id" INTEGER NOT NULL,

      CONSTRAINT "deal_comments_pkey" PRIMARY KEY ("id")
  );

  -- AddForeignKey
  ALTER TABLE "deal_comments" ADD CONSTRAINT "deal_comments_deal_id_fkey"
  FOREIGN KEY ("deal_id") REFERENCES "deals"("id") ON DELETE CASCADE ON UPDATE CASCADE;
  ```

### Міграція 2: Зміна існуючої таблиці (`20261216224708_add_client_telegram`)
* **Зміна:** у модель `clients` додано опціональне поле `telegram` (`String? @db.VarChar(100)`).
* **Команда:** `npx prisma migrate dev --name add_client_telegram`
* **Модель у `prisma/schema.prisma` (До / Після):**
  ```prisma
  // До:
  model clients {
    id                  Int       @id @default(autoincrement())
    company_id          Int
    contact_first_name  String    @db.VarChar(100)
    contact_last_name   String    @db.VarChar(100)
    contact_middle_name String?   @db.VarChar(100)
    phone               String    @db.VarChar(50)
    email               String    @unique @db.VarChar(255)
    created_at          DateTime  @default(now()) @db.Timestamptz(6)
    companies           companies @relation(fields: [company_id], references: [id], onUpdate: NoAction)
    deals               deals[]

    @@index([company_id], map: "idx_clients_company_id")
  }

  // Після:
  model clients {
    id                  Int       @id @default(autoincrement())
    company_id          Int
    contact_first_name  String    @db.VarChar(100)
    contact_last_name   String    @db.VarChar(100)
    contact_middle_name String?   @db.VarChar(100)
    phone               String    @db.VarChar(50)
    email               String    @unique @db.VarChar(255)
    telegram            String?   @db.VarChar(100)
    created_at          DateTime  @default(now()) @db.Timestamptz(6)
    companies           companies @relation(fields: [company_id], references: [id], onUpdate: NoAction)
    deals               deals[]

    @@index([company_id], map: "idx_clients_company_id")
  }
  ```
* **SQL-скрипт міграції (`add_client_telegram`):**
  ```sql
  -- AlterTable
  ALTER TABLE "clients" ADD COLUMN     "telegram" VARCHAR(100);
  ```

### Міграція 3: Видалення стовпця (`20261216224727_drop_client_telegram`)
* **Зміна:** із моделі `clients` видалено поле `telegram`.
* **Команда:** `npx prisma migrate dev --name drop_client_telegram`
* **SQL-скрипт міграції (`drop_client_telegram`):**
  ```sql
  -- AlterTable
  ALTER TABLE "clients" DROP COLUMN "telegram";
  ```

---

## 3. Перевірка таблиці `_prisma_migrations`

```sql
SELECT migration_name,
       left(checksum, 12) AS checksum,
       to_char(finished_at, 'YYYY-MM-DD HH24:MI:SS') AS finished_at,
       applied_steps_count
FROM _prisma_migrations
ORDER BY started_at;
```

**Результат:**
```text
             migration_name             |   checksum   |     finished_at     | applied_steps_count 
----------------------------------------+--------------+---------------------+---------------------
 0_init                                 | 520f0e0e6201 | 2026-12-17 00:46:30 |                   0
 20261216224648_add_deal_comments_table | 4b7f28a9dc7d | 2026-12-17 00:46:48 |                   1
 20261216224708_add_client_telegram     | 2c83b4fe7955 | 2026-12-17 00:47:08 |                   1
 20261216224727_drop_client_telegram    | 8686aee9a81b | 2026-12-17 00:47:27 |                   1
(4 rows)
```

---

## 4. Перевірка через клієнт Prisma (`test.js`)

```javascript
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const createdComment = await prisma.dealComment.create({
    data: {
      comment: 'Клієнт погодив комерційну пропозицію та очікує договір.',
      deal_id: 3
    }
  });
  console.log('Створений коментар:', createdComment);

  const dealsWithComments = await prisma.deals.findMany({
    where: { id: 3 },
    include: {
      clients: {
        include: { companies: true }
      },
      comments: true
    }
  });
  console.log('Угода з коментарями:', JSON.stringify(dealsWithComments, null, 2));
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

**Вивід терміналу при запуску `node test.js`:**
```text
Створений коментар: {
  id: 1,
  comment: 'Клієнт погодив комерційну пропозицію та очікує договір.',
  created_at: 2026-12-16T22:47:43.670Z,
  deal_id: 3
}
Угода з коментарями: [
  {
    "id": 3,
    "client_id": 3,
    "manager_id": 3,
    "status": "negotiation",
    "created_at": "2026-09-28T06:30:00.000Z",
    "updated_at": "2026-10-15T14:20:00.000Z",
    "clients": {
      "id": 3,
      "company_id": 3,
      "contact_first_name": "Богдан",
      "contact_last_name": "Коваленко",
      "contact_middle_name": "Ігорович",
      "phone": "+380633334455",
      "email": "b2b@rozetka.ua",
      "created_at": "2026-09-20T12:40:00.000Z",
      "companies": {
        "id": 3,
        "name": "ТОВ «Розетка Маркетплейс»",
        "created_at": "2026-09-20T12:40:00.000Z"
      }
    },
    "comments": [
      {
        "id": 1,
        "comment": "Клієнт погодив комерційну пропозицію та очікує договір.",
        "created_at": "2026-12-16T22:47:43.670Z",
        "deal_id": 3
      }
    ]
  }
]
```

Фінальна синхронізація схеми та перевірка статусу міграцій:
```bash
npx prisma db pull
npx prisma migrate status
```
