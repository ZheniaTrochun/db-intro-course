# Лабораторна робота №6. Міграції схем за допомогою Prisma ORM

Виконавець: Цуркан Артем ІМ-51

Предметна область: журнал боїв і втрат військового театру (Hearts of Iron IV, Theater Combat Log).

## 1. Ініціалізація та інтроспекція бази з Лаби 5

Проєкт налаштовано з PostgreSQL 17 (`hoi4_combat_log` у 3НФ після п'ятої лабораторної) та Prisma 6.19.3. Після налаштування `DATABASE_URL` у `.env` виконано:

```bash
npx prisma db pull
```

Prisma прочитала всі 14 таблиць з бази і записала їх у [prisma/schema.prisma](./prisma/schema.prisma). Щоб нові міграції застосовувалися поверх уже заповненої бази без скидання даних, створено початкову baseline-міграцію `0_init` (`prisma/migrations/0_init/migration.sql`) і позначено її як застосовану через `npx prisma migrate resolve --applied 0_init`.

## 2. Міграція 1: додавання нової таблиці `battle_notes`

Назва міграції: `20261216170849_add_battle_notes_table`.

Мета зміни: дати можливість прикріплювати текстові нотатки після бою (after-action notes) до будь-якого запису в `battles` із каскадним видаленням.

### Модель Prisma (після зміни)

```prisma
model battle_notes {
  note_id    Int      @id @default(autoincrement())
  battle_id  Int
  author_tag String   @db.VarChar(3)
  note_text  String
  created_at DateTime @default(now()) @db.Timestamp(6)
  battles    battles  @relation(fields: [battle_id], references: [battle_id], onDelete: Cascade, onUpdate: NoAction)
}
```

### Згенерований SQL

```sql
CREATE TABLE "battle_notes" (
    "note_id" SERIAL NOT NULL,
    "battle_id" INTEGER NOT NULL,
    "author_tag" VARCHAR(3) NOT NULL,
    "note_text" TEXT NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "battle_notes_pkey" PRIMARY KEY ("note_id")
);

ALTER TABLE "battle_notes"
ADD CONSTRAINT "battle_notes_battle_id_fkey"
FOREIGN KEY ("battle_id") REFERENCES "battles"("battle_id")
ON DELETE CASCADE ON UPDATE NO ACTION;
```

## 3. Міграція 2: додавання поля `is_obsolete` в `equipment_types`

Назва міграції: `20261216170919_add_equipment_obsolete_flag`.

Мета зміни: у HoI4 старі моделі техніки позначають застарілими в логістиці. Додано булевий прапорець `is_obsolete` зі значенням за замовчуванням `false`.

### Модель Prisma (до і після)

До:
```prisma
model equipment_types {
  equipment_id            Int                       @id @default(autoincrement())
  name                    String                    @unique @db.VarChar(100)
  category                String                    @db.VarChar(30)
  production_cost_ic      Decimal                   @db.Decimal(8, 2)
  reliability             Decimal                   @default(0.80) @db.Decimal(3, 2)
  battle_equipment_losses battle_equipment_losses[]
}
```

Після:
```prisma
model equipment_types {
  equipment_id            Int                       @id @default(autoincrement())
  name                    String                    @unique @db.VarChar(100)
  category                String                    @db.VarChar(30)
  production_cost_ic      Decimal                   @db.Decimal(8, 2)
  reliability             Decimal                   @default(0.80) @db.Decimal(3, 2)
  is_obsolete             Boolean                   @default(false)
  battle_equipment_losses battle_equipment_losses[]
}
```

### Згенерований SQL

```sql
ALTER TABLE "equipment_types" ADD COLUMN "is_obsolete" BOOLEAN NOT NULL DEFAULT false;
```

## 4. Міграція 3: видалення стовпця `supply_hub_present` із `provinces`

Назва міграції: `20261216171030_drop_province_supply_hub_column`.

Мета зміни: прибрати зайвий атрибут логістики `supply_hub_present`, який не використовується у вкладках Combat Log.

### Модель Prisma (до і після)

До:
```prisma
model provinces {
  province_id        Int               @id @default(autoincrement())
  name               String            @db.VarChar(100)
  terrain_type       String            @db.VarChar(30)
  supply_hub_present Boolean           @default(false)
  region_id          Int
  battles            battles[]
  strategic_regions  strategic_regions @relation(fields: [region_id], references: [region_id], onUpdate: NoAction)
}
```

Після:
```prisma
model provinces {
  province_id       Int               @id @default(autoincrement())
  name              String            @db.VarChar(100)
  terrain_type      String            @db.VarChar(30)
  region_id         Int
  battles           battles[]
  strategic_regions strategic_regions @relation(fields: [region_id], references: [region_id], onUpdate: NoAction)
}
```

### Згенерований SQL

```sql
ALTER TABLE "provinces" DROP COLUMN "supply_hub_present";
```

## 5. Перевірка міграцій і запитів через Prisma Client

Статус усіх 4 міграцій (`0_init` + 3 зміни схеми) зафіксовано у [results/migrate_status.txt](./results/migrate_status.txt):

```text
4 migrations found in prisma/migrations
Database schema is up to date!
```

Роботу нової таблиці `battle_notes` і прапорця `equipment_types.is_obsolete` перевірено скриптом [verify.js](./verify.js). Скрипт додав нотатку до битви під Києвом (`battle_id = 1`), позначив `Anti-Tank Gun I` як застарілу техніку та зчитав бій разом із провінцією й нотатками. Повний вивід термінала збережено у [results/client_output.txt](./results/client_output.txt).
