# Лабораторна робота 6: міграції схем за допомогою Prisma ORM

## Мета

Розвинути схему бази даних із лабораторної роботи 5 за допомогою міграцій Prisma ORM і перевірити зміни запитами через клієнт Prisma.

## Середовище

Використано Prisma ORM 8 та PostgreSQL. Відмінності від умови: замість `schema.prisma` з Prisma 7 тут контракт `src/prisma/schema.prisma` формату Prisma 8, а міграції зберігаються в `migrations/app/` як `migration.ts`, `migration.json` та `ops.json`.

Цикл для кожної зміни:

```bash
npx prisma contract emit
npx prisma migration plan --name <назва>
npx prisma migration show <папка>
npx prisma db migrate --advance-ref db
```

## Початковий стан: `20261205T0131_baseline`

Схему бази з лабораторної роботи 5 описано в контракті, базу підписано командою `npx prisma db sign`. Baseline містить 82 операції і до наявної бази не застосовувалася, бо таблиці вже існували.

## Міграція 1: `20261205T0137_add_venue_social_link`

Додано таблицю посилань на соцмережі закладу (4 операції).

**До:** моделі `VenueSocialLink` не було.

**Після:**

```prisma
model VenueSocialLink {
  linkId   Int    @id @default(autoincrement()) @map("link_id")
  venueId  Int    @map("venue_id")
  platform String
  url      String
  venue    Venue  @relation(fields: [venueId], references: [venueId], onDelete: Cascade)

  @@unique([venueId, platform])
  @@map("venue_social_link")
}
```

У модель `Venue` додано поле `socialLinks VenueSocialLink[]`.

**SQL:**

```sql
-- Реконструкція за контрактом, імена обмежень та індексу пропущено
CREATE TABLE "public"."venue_social_link" (
  "link_id" SERIAL NOT NULL,
  "platform" text NOT NULL,
  "url" text NOT NULL,
  "venue_id" int4 NOT NULL,
  PRIMARY KEY ("link_id")
);
ALTER TABLE "public"."venue_social_link" ADD UNIQUE ("venue_id", "platform");
CREATE INDEX ON "public"."venue_social_link" ("venue_id");
ALTER TABLE "public"."venue_social_link"
  ADD FOREIGN KEY ("venue_id") REFERENCES "public"."venue" ("venue_id") ON DELETE CASCADE;
```

## Міграція 2: `20261205T0142_add_menu_item_category`

Додано необов'язкову категорію позиції меню (1 операція).

**До:**

```prisma
isAvailable Boolean @default(true) @map("is_available")
```

**Після:**

```prisma
isAvailable Boolean @default(true) @map("is_available")
category    String?
```

**SQL:**

```sql
ALTER TABLE "public"."menu_item" ADD COLUMN "category" text;
```

## Міграція 3: `20261205T0157_drop_venue_website`

Видалено стовпець `website` з таблиці `venue` (1 операція, дані стовпця втрачаються).

**До:**

```prisma
phoneNumber String(storage: varchar, length: 20) @map("phone_number")
website     String
```

**Після:**

```prisma
phoneNumber String(storage: varchar, length: 20) @map("phone_number")
```

**SQL:**

```sql
ALTER TABLE "public"."venue" DROP COLUMN "website";
```

### Виправлена проблема

Спочатку третю міграцію було сплановано до застосування другої, тому історія розгалузилася. Незастосовану міграцію видалено, застосовано другу, а третю сплановано заново.

## Перевірка

`npx prisma migration status` показує `Up to date`, а `npx prisma db verify`:

```
✔ The database's contract signature and schema match the contract
```

Тестовий скрипт `src/test.ts`:

```ts
import "dotenv/config";
import { db } from "./prisma/db";

async function main() {
  const city = await db.orm.public.City.create({ name: "Київ", region: "Київська" });

  const venue = await db.orm.public.Venue.create({
    cityId: city.cityId,
    name: "Test Shawarma",
    description: "Тестовий заклад",
    address: "вул. Тестова, 1",
    latitude: 50.45,
    longitude: 30.52,
    phoneNumber: "+380000000000",
  });

  await db.orm.public.VenueSocialLink.create({
    venueId: venue.venueId,
    platform: "instagram",
    url: "https://example.com",
  });

  await db.orm.public.MenuItem.create({
    venueId: venue.venueId,
    name: "Шаурма класична",
    description: "350 г",
    price: "150.00",
    category: "шаурма",
  });

  const result = await db.orm.public.Venue
    .where({ venueId: venue.venueId })
    .include("socialLinks")
    .include("menuItems")
    .all();

  console.dir(result, { depth: null });
}

main()
  .catch(console.error)
  .finally(() => db.close());
```

Команда `npx tsx src/test.ts` створює місто, заклад, посилання та позицію меню і читає заклад разом зі зв'язками. Результат:

```js
[
  {
    address: 'вул. Тестова, 1',
    cityId: 8,
    createdAt: 2026-12-05T01:59:05.175Z,
    createdBy: null,
    description: 'Тестовий заклад',
    latitude: 50.45,
    longitude: 30.52,
    name: 'Test Shawarma',
    phoneNumber: '+380000000000',
    status: 'pending',
    venueId: 18,
    socialLinks: [
      { linkId: 1, platform: 'instagram', url: 'https://example.com', venueId: 18 }
    ],
    menuItems: [
      {
        category: 'шаурма',
        description: '350 г',
        isAvailable: true,
        menuItemId: 16,
        name: 'Шаурма класична',
        price: '150.00',
        venueId: 18
      }
    ]
  }
]
```

## Висновок

Схему бази розвинуто трьома окремими міграціями: додано таблицю `venue_social_link`, додано стовпець `menu_item.category` та видалено стовпець `venue.website`. Тестовий скрипт підтвердив, що вставка й читання пов'язаних даних працюють.