# Лабораторна 6: Міграції Prisma

### Юнцов Олександр ІМ-о51

## Початкова схема

База з лаби 5 створена не через Prisma Migrate, тому перед першою міграцією зафіксовано поточний стан як `0_init`

```bash
npx prisma db pull
mkdir prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema prisma/schema.prisma --script > prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

## 1. Нова таблиця

Додано таблицю `target_sighting`, та поле для зворотнього зв'язку у таблиці `air_target`

```prisma
model target_sighting {
  sighting_id Int        @id @default(autoincrement())
  target_id   Int
  latitude    Decimal    @db.Decimal(9, 6)
  longitude   Decimal    @db.Decimal(9, 6)
  speed_kmh   Int?
  seen_at     DateTime   @default(now()) @db.Timestamp(6)
  air_target  air_target @relation(fields: [target_id], references: [target_id], onDelete: Cascade)

  @@index([target_id])
}

model air_target {
  // ...
  target_sighting target_sighting[]
}
```

SQL

```sql
CREATE TABLE "target_sighting" (
    "sighting_id" SERIAL NOT NULL,
    "target_id" INTEGER NOT NULL,
    "latitude" DECIMAL(9,6) NOT NULL,
    "longitude" DECIMAL(9,6) NOT NULL,
    "speed_kmh" INTEGER,
    "seen_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "target_sighting_pkey" PRIMARY KEY ("sighting_id")
);

CREATE INDEX "target_sighting_target_id_idx" ON "target_sighting"("target_id");

ALTER TABLE "target_sighting" ADD CONSTRAINT "target_sighting_target_id_fkey" FOREIGN KEY ("target_id") 
 REFERENCES "air_target"("target_id") ON DELETE CASCADE ON UPDATE CASCADE;
```

## 2. Зміна наявної таблиці

У `air_target` додано булеве поле `is_confirmed`, за замовчуванням `false`

До:
```prisma
model air_target {
  // ...
  last_seen_at   DateTime @default(now()) @db.Timestamp(6)
}
```

Після:
```prisma
model air_target {
  // ...
  last_seen_at   DateTime @default(now()) @db.Timestamp(6)
  is_confirmed   Boolean  @default(false)
}
```

SQL:
```sql
ALTER TABLE "air_target" ADD COLUMN     "is_confirmed" BOOLEAN NOT NULL DEFAULT false;
```

## 3. Видалення стовпця

З `target_type` видалено стовпець `weight_kg`

До:
```prisma
model target_type {
  max_speed_kmh  Int?
  weight_kg      Decimal? @db.Decimal(8, 1)
}
```

Після:
```prisma
model target_type {
  max_speed_kmh  Int?
}
```

SQL:
```sql
ALTER TABLE "target_type" DROP COLUMN "weight_kg";
```

## Перевірка через Prisma Client

Скріншоти лежать у цьому репозиторії, пронумеровані згідно номеру кроку 1-3.





