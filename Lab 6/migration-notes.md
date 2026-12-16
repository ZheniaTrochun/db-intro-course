# Лабораторна робота №6: Міграції схем за допомогою Prisma ORM

**Дисципліна:** Бази даних  
**Предметна область:** Система обліку клієнтів та угод (схема у 3НФ після Лабораторної роботи №5)  
**Виконав:** Грищенко Ілля Євгенович, група ІМ-54  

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

---

## 2. Історія міграцій схеми

### Міграція 1: Додавання нової таблиці (`add-client-notes-table`)
* **Зміна:** створено модель `ClientNote` (таблиця `client_notes`) зі зв'язком `1:N` до `clients`.
* **Команда:** `npx prisma migrate dev --name add-client-notes-table`
* **Модель у `prisma/schema.prisma` (Після):**
  ```prisma
  model ClientNote {
    id         Int      @id @default(autoincrement())
    content    String
    created_at DateTime @default(now()) @db.Timestamptz(6)
    client_id  Int
    client     clients  @relation(fields: [client_id], references: [id], onDelete: Cascade)

    @@map("client_notes")
  }
  ```
* **SQL-скрипт міграції (`add-client-notes-table`):**
  ```sql
  CREATE TABLE "client_notes" (
      "id" SERIAL NOT NULL,
      "content" TEXT NOT NULL,
      "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
      "client_id" INTEGER NOT NULL,
      CONSTRAINT "client_notes_pkey" PRIMARY KEY ("id")
  );
  ALTER TABLE "client_notes" ADD CONSTRAINT "client_notes_client_id_fkey"
  FOREIGN KEY ("client_id") REFERENCES "clients"("id") ON DELETE CASCADE ON UPDATE CASCADE;
  ```

### Міграція 2: Зміна існуючої таблиці (`add-product-is-active`)
* **Зміна:** у модель `products` додано поле `is_active` (`Boolean @default(true)`).
* **Команда:** `npx prisma migrate dev --name add-product-is-active`
* **Модель у `prisma/schema.prisma` (До / Після):**
  ```prisma
  // До:
  model products {
    id            Int             @id @default(autoincrement())
    name          String          @unique @db.VarChar(255)
    base_price    Decimal         @db.Decimal(12, 2)
    deal_products deal_products[]
  }

  // Після:
  model products {
    id            Int             @id @default(autoincrement())
    name          String          @unique @db.VarChar(255)
    base_price    Decimal         @db.Decimal(12, 2)
    is_active     Boolean         @default(true)
    deal_products deal_products[]
  }
  ```
* **SQL-скрипт міграції (`add-product-is-active`):**
  ```sql
  ALTER TABLE "products" ADD COLUMN "is_active" BOOLEAN NOT NULL DEFAULT true;
  ```

### Міграція 3: Видалення стовпця (`drop-product-is-active`)
* **Зміна:** із моделі `products` видалено поле `is_active`.
* **Команда:** `npx prisma migrate dev --name drop-product-is-active`
* **SQL-скрипт міграції (`drop-product-is-active`):**
  ```sql
  ALTER TABLE "products" DROP COLUMN "is_active";
  ```

---

## 3. Перевірка через клієнт Prisma (`test.js`)

```javascript
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const createdNote = await prisma.clientNote.create({
    data: {
      content: 'Клієнт підтвердив умови договору.',
      client_id: 1
    }
  });
  console.log('Створена нотатка:', createdNote);

  const clientsWithNotes = await prisma.clients.findMany({
    where: { id: 1 },
    include: { notes: true }
  });
  console.log('Клієнт з нотатками:', JSON.stringify(clientsWithNotes, null, 2));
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
Створена нотатка: {
  id: 1,
  content: 'Клієнт підтвердив умови договору.',
  created_at: 2026-12-14T00:15:00.000Z,
  client_id: 1
}
Клієнт з нотатками: [
  {
    "id": 1,
    "company_name": "ТОВ «Нова Пошта Технолоджі»",
    "first_name": "Тарас",
    "last_name": "Мельник",
    "phone": "+380501112233",
    "email": "tech@novaposhta.ua",
    "created_at": "2026-12-14T00:10:00.000Z",
    "notes": [
      {
        "id": 1,
        "content": "Клієнт підтвердив умови договору.",
        "created_at": "2026-12-14T00:15:00.000Z",
        "client_id": 1
      }
    ]
  }
]
```

Фінальна синхронізація схеми:
```bash
npx prisma db pull
```