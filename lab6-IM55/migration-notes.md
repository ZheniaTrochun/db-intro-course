# Лабораторна робота 6 - міграції Prisma

## Налаштування Prisma (Варенко Катерина)

Підключено Prisma 6 до бази з лаб5 і виконано `npx prisma db pull`, який створив 9 моделей у `schema.prisma`. Щоб Prisma вважала наявну базу своєю і не пропонувала її скинути, було зроблено стартову міграцію `0_init` через `prisma migrate diff` і позначено її застосованою командою `prisma migrate resolve --applied 0_init`.

## Міграція 1: 20261201192109_add_is_active_to_address (Варенко Катерина)

Я додала до адреси новий стовпець `is_active`, тобто адресу, на яку вже є замовлення, видалити не можна (ON DELETE RESTRICT), але клієнт до прикладу міг переїхати і хоче прибрати стару адресу зі свого списку. Тепер її можна просто зробити неактивною, а історія замовлень лишиться. Для всіх наявних адрес значення за замовчуванням `true`.

**До:**

```prisma
model address {
  id          Int      @id @default(autoincrement())
  customer_id Int
  country     String   @db.VarChar(100)
  city        String   @db.VarChar(100)
  street      String   @db.VarChar(255)
  postal_code String?  @db.VarChar(20)
  customer    customer @relation(fields: [customer_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  orders      orders[]
}
```

**Після:**

```prisma
model address {
  id          Int      @id @default(autoincrement())
  customer_id Int
  country     String   @db.VarChar(100)
  city        String   @db.VarChar(100)
  street      String   @db.VarChar(255)
  postal_code String?  @db.VarChar(20)
  customer    customer @relation(fields: [customer_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  orders      orders[]
  is_active   Boolean  @default(true)
}
```

**SQL міграції:**

```sql
ALTER TABLE "address" ADD COLUMN "is_active" BOOLEAN NOT NULL DEFAULT true;
```
