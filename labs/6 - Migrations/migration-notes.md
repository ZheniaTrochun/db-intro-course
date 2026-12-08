# Звіт з Лабораторної роботи №6

**Дисципліна:** Бази даних  
**Тема:** Міграції схем бази даних за допомогою ORM (`Drizzle ORM`)  
**Предметна область:** Система бронювання залізничних квитків `EasyRail`  
**СУБД:** PostgreSQL 18 Alpine (Docker) | **ORM:** Drizzle ORM (`drizzle-orm` + `drizzle-kit`)

---

## Мета роботи

Розвинути реляційну схему бази даних `EasyRail` за допомогою механізму декларативних міграцій `Drizzle ORM`: перенести в код схеми (`src/db/schema.ts`, `src/db/relations.ts`) зміни нормалізації до 3НФ (з Лабораторної роботи №5), згенерувати версійну SQL-міграцію, застосувати її до PostgreSQL та перевірити роботу нових таблиць і зв’язків через Drizzle Client і Drizzle Studio.

> **Примітка щодо стеку:** У базовій методичці як приклад наведено Prisma ORM (`schema.prisma`, `prisma migrate`), однак у командному проєкті `EasyRail` використовується **Drizzle ORM** (`src/db/schema.ts`, `src/db/relations.ts`, `drizzle-kit generate` / `migrate` / `studio`), який реалізує аналогічний workflow міграцій і типобезпечних запитів.

---

## Файли роботи

- Завдання лабораторної роботи: [lab_6.md](lab_6.md)
- Конфігурація Drizzle Kit: [drizzle.config.ts](drizzle.config.ts)
- Опис схеми та зв’язків: [src/db/schema.ts](src/db/schema.ts), [src/db/relations.ts](src/db/relations.ts)
- Модуль підключення та запуску міграцій: [src/db/pool.ts](src/db/pool.ts), [src/db/index.ts](src/db/index.ts), [src/db/migrate.ts](src/db/migrate.ts)
- Згенеровані SQL-міграції та snapshot-історія: [drizzle/0000_opposite_the_call.sql](drizzle/0000_opposite_the_call.sql), [drizzle/0001_sharp_queen_noir.sql](drizzle/0001_sharp_queen_noir.sql), [drizzle/meta/_journal.json](drizzle/meta/_journal.json)
- Скрипт перевірки міграцій через Drizzle Client: [check-migrations.ts](check-migrations.ts)

---

## 0. Базова схема (`0000_opposite_the_call.sql`)

Початкова міграція `0000_opposite_the_call.sql` зафіксувала базову схему `EasyRail` до нормалізації 3НФ (11 таблиць і 9 ENUM-типів):
`stations`, `users`, `passengers`, `carriage_type_list`, `routes`, `carriages`, `seat_templates_list`, `trips`, `stops`, `ticket_segment`, `refunds`.

У початковому стані схема містила такі проблеми, виявлені в Лабораторній роботі №5:
1. `routes.schedule_rule` зберігав агреговані значення (`DAILY`, `WEEKDAYS`, `WEEKENDS`) разом з окремими днями тижня (порушення 1НФ).
2. `carriage_type_list.number_of_seats` дублював кількість місць із `seat_templates_list` (похідний атрибут).
3. `ticket_segment` змішував платіжну сесію (`user_id`, `created_at`, `hold_expires_at`, `paid_at`, `payment_transaction_id`), сегмент поїздки (`from_station_id`, `to_station_id`) та незмінний зліпок документа (`passenger_lastname`, `passenger_name`, `from_station_name`, `to_station_name`, `departure_time`, `arrival_time`).

---

## 1. Міграція `0001_sharp_queen_noir` (перехід до 3НФ)

Нижче наведено деталізацію всіх змін схеми у `src/db/schema.ts`, `src/db/relations.ts` та відповідного SQL із `drizzle/0001_sharp_queen_noir.sql`.

### 1.1. Виділення таблиці `route_days` та заміна `schedule_rule` на `day_of_week` (1НФ)

**Що змінено:**
- ENUM `schedule_rule` перетворено на `day_of_week` із сімома атомарними значеннями (`MONDAY`..`SUNDAY`).
- З таблиці `routes` видалено колонку `schedule_rule`.
- Додано таблицю `route_days` зі складеним первинним ключем `(route_id, day_of_week)` та зовнішнім ключем на `routes(route_id)` з `ON DELETE CASCADE`.

**Було (`src/db/schema.ts`):**
```ts
export const scheduleRule = pgEnum("schedule_rule", [
	'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY',
	'DAILY', 'WEEKDAYS', 'WEEKENDS',
]);

export const routes = pgTable("routes", {
	routeId: uuid("route_id").default(sql`uuidv7()`).primaryKey().notNull(),
	routeName: varchar("route_name", { length: 100 }).notNull(),
	baseSegmentPrice: integer("base_segment_price").default(50).notNull(),
	routeNumber: varchar("route_number", { length: 10 }).notNull(),
	routeStatus: routeStatus("route_status").default('INACTIVE').notNull(),
	scheduleRule: scheduleRule("schedule_rule").notNull(),
	trainType: trainType("train_type").default('INTERCITY').notNull(),
}, ...);
```

**Стало (`src/db/schema.ts`):**
```ts
export const dayOfWeek = pgEnum('day_of_week', [
	'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY',
]);

export const routes = pgTable('routes', {
	routeId: uuid('route_id').default(sql`uuidv7()`).primaryKey().notNull(),
	routeName: varchar('route_name', { length: 100 }).notNull(),
	baseSegmentPrice: integer('base_segment_price').default(50).notNull(),
	routeNumber: varchar('route_number', { length: 10 }).notNull(),
	routeStatus: routeStatus('route_status').default('INACTIVE').notNull(),
	trainType: trainType('train_type').default('INTERCITY').notNull(),
}, ...);

export const routeDays = pgTable('route_days', {
	routeId: uuid('route_id').notNull(),
	dayOfWeek: dayOfWeek('day_of_week').notNull(),
}, table => [
	primaryKey({ columns: [table.routeId, table.dayOfWeek] }),
	foreignKey({
		columns: [table.routeId],
		foreignColumns: [routes.routeId],
		name: 'route_days_route_id_fkey',
	}).onDelete('cascade'),
]);
```

**SQL міграції (`0001_sharp_queen_noir.sql`):**
```sql
ALTER TYPE "public"."schedule_rule" RENAME TO "day_of_week";
CREATE TABLE "route_days" (
	"route_id" uuid NOT NULL,
	"day_of_week" "day_of_week" NOT NULL,
	CONSTRAINT "route_days_route_id_day_of_week_pk" PRIMARY KEY("route_id","day_of_week")
);
ALTER TABLE "routes" DROP COLUMN "schedule_rule";
ALTER TABLE "route_days" ALTER COLUMN "day_of_week" SET DATA TYPE text;
DROP TYPE "public"."day_of_week";
CREATE TYPE "public"."day_of_week" AS ENUM('MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY');
ALTER TABLE "route_days" ALTER COLUMN "day_of_week" SET DATA TYPE "public"."day_of_week" USING "day_of_week"::"public"."day_of_week";
ALTER TABLE "route_days" ADD CONSTRAINT "route_days_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."routes"("route_id") ON DELETE cascade ON UPDATE no action;
```

---

### 1.2. Видалення похідного поля `number_of_seats` із `carriage_type_list`

**Що змінено:**
- Видалено колонку `number_of_seats` та обмеження `carriage_type_list_number_of_seats_check`, оскільки місткість вагона обчислюється через `COUNT(*)` по `seat_templates_list`.

**Було (`src/db/schema.ts`):**
```ts
export const carriageTypeList = pgTable("carriage_type_list", {
	carriageTypeId: uuid("carriage_type_id").default(sql`uuidv7()`).primaryKey().notNull(),
	carriageType: carriageType("carriage_type").notNull(),
	carriageTypePriceMultiplier: integer("carriage_type_price_multiplier").default(100).notNull(),
	numberOfSeats: integer("number_of_seats").notNull(),
}, (table) => [
	unique("carriage_type_list_carriage_type_key").on(table.carriageType),
	check("carriage_type_list_carriage_type_price_multiplier_check", sql`carriage_type_price_multiplier > 0`),
	check("carriage_type_list_number_of_seats_check", sql`number_of_seats > 0`),
]);
```

**Стало (`src/db/schema.ts`):**
```ts
export const carriageTypeList = pgTable('carriage_type_list', {
	carriageTypeId: uuid('carriage_type_id').default(sql`uuidv7()`).primaryKey().notNull(),
	carriageType: carriageType('carriage_type').notNull(),
	carriageTypePriceMultiplier: integer('carriage_type_price_multiplier').default(100).notNull(),
}, table => [
	unique('carriage_type_list_carriage_type_key').on(table.carriageType),
	check('carriage_type_list_carriage_type_price_multiplier_check', sql`carriage_type_price_multiplier > 0`),
]);
```

**SQL міграції (`0001_sharp_queen_noir.sql`):**
```sql
ALTER TABLE "carriage_type_list" DROP CONSTRAINT "carriage_type_list_number_of_seats_check";
ALTER TABLE "carriage_type_list" DROP COLUMN "number_of_seats";
```

---

### 1.3. Створення таблиці `orders` та винесення платіжної сесії з `ticket_segment`

**Що змінено:**
- Створено нову таблицю `orders` (`order_id`, `user_id`, `payment_transaction_id`, `created_at`, `hold_expires_at`, `paid_at`).
- Додано зовнішній ключ `orders.user_id -> users.user_id` (`ON DELETE RESTRICT`), унікальне обмеження `payment_transaction_id` (дозволяє множинні `NULL` до оплати й гарантує ідемпотентність реальної оплати) та обмеження `CHECK (hold_expires_at >= created_at)`.
- **Рішення щодо `total_price`:** на відміну від початкової чернетки Лаби №5, колонку `total_price` у `orders` свідомо не додавали, оскільки це похідний агрегат `SUM(ticket_segment.price)`, зберігання якого створювало б ризик аномалії оновлення при поверненні чи скасуванні окремих сегментів.
- У `ticket_segment` додано зовнішній ключ `order_id -> orders.order_id` (`ON DELETE RESTRICT`) та видалено перенесені поля (`user_id`, `created_at`, `hold_expires_at`, `paid_at`, `payment_transaction_id`).

**Було (`src/db/schema.ts` — фрагмент `ticketSegment`):**
```ts
// таблиця orders відсутня
export const ticketSegment = pgTable("ticket_segment", {
	ticketId: uuid("ticket_id").default(sql`uuidv7()`).primaryKey().notNull(),
	userId: uuid("user_id").notNull(),
	// ...
	createdAt: timestamp("created_at", { withTimezone: true, mode: 'string' }).defaultNow().notNull(),
	holdExpiresAt: timestamp("hold_expires_at", { withTimezone: true, mode: 'string' }).default(sql`(now() + '00:10:00'::interval)`),
	paidAt: timestamp("paid_at", { withTimezone: true, mode: 'string' }),
	paymentTransactionId: text("payment_transaction_id"),
	// ...
}, (table) => [
	foreignKey({
		columns: [table.userId],
		foreignColumns: [users.userId],
		name: "ticket_segment_user_id_fkey",
	}).onDelete("restrict"),
	unique("ticket_segment_payment_transaction_id_key").on(table.paymentTransactionId),
	// ...
]);
```

**Стало (`src/db/schema.ts` — `orders` та оновлення `ticketSegment`):**
```ts
export const orders = pgTable('orders', {
	orderId: uuid('order_id').default(sql`uuidv7()`).primaryKey().notNull(),
	userId: uuid('user_id').notNull(),
	paymentTransactionId: text('payment_transaction_id'),
	createdAt: timestamp('created_at', { withTimezone: true, mode: 'string' }).defaultNow().notNull(),
	holdExpiresAt: timestamp('hold_expires_at', { withTimezone: true, mode: 'string' })
		.default(sql`(now() + '00:10:00'::interval)`),
	paidAt: timestamp('paid_at', { withTimezone: true, mode: 'string' }),
}, table => [
	foreignKey({
		columns: [table.userId],
		foreignColumns: [users.userId],
		name: 'orders_user_id_fkey',
	}).onDelete('restrict'),
	unique('orders_payment_transaction_id_key').on(table.paymentTransactionId),
	check('orders_hold_expires_at_check', sql`hold_expires_at >= created_at`),
]);
```

**SQL міграції (`0001_sharp_queen_noir.sql`):**
```sql
CREATE TABLE "orders" (
	"order_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"user_id" uuid NOT NULL,
	"payment_transaction_id" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"hold_expires_at" timestamp with time zone DEFAULT (now() + '00:10:00'::interval),
	"paid_at" timestamp with time zone,
	CONSTRAINT "orders_payment_transaction_id_key" UNIQUE("payment_transaction_id"),
	CONSTRAINT "orders_hold_expires_at_check" CHECK (hold_expires_at >= created_at)
);
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_payment_transaction_id_key";
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_user_id_fkey";
ALTER TABLE "ticket_segment" ADD COLUMN "order_id" uuid NOT NULL;
ALTER TABLE "orders" ADD CONSTRAINT "orders_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("user_id") ON DELETE restrict ON UPDATE no action;
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "public"."orders"("order_id") ON DELETE restrict ON UPDATE no action;
ALTER TABLE "ticket_segment" DROP COLUMN "user_id";
ALTER TABLE "ticket_segment" DROP COLUMN "created_at";
ALTER TABLE "ticket_segment" DROP COLUMN "hold_expires_at";
ALTER TABLE "ticket_segment" DROP COLUMN "paid_at";
ALTER TABLE "ticket_segment" DROP COLUMN "payment_transaction_id";
```

---

### 1.4. Виділення `ticket_snapshot` та прив’язка `ticket_segment` до `stops`

**Що змінено:**
- У `ticket_segment` поля `from_station_id` / `to_station_id` перейменовано на `from_stop_id` / `to_stop_id` з зовнішніми ключами на `stops(stop_id)` (`ON DELETE RESTRICT`) та обмеженням `chk_ticket_stops CHECK (from_stop_id <> to_stop_id)`.
- Створено таблицю `ticket_snapshot` зі зв’язком `1:1` до `ticket_segment` (`ticket_id` як PK і FK) та перевіркою `chk_snapshot_times CHECK (arrival_time > departure_time)`.
- Поля зліпка (`passenger_lastname`, `passenger_name`, `from_station_name`, `to_station_name`, `departure_time`, `arrival_time`) перенесено з `ticket_segment` до `ticket_snapshot`.

**SQL міграції (`0001_sharp_queen_noir.sql`):**
```sql
CREATE TABLE "ticket_snapshot" (
	"ticket_id" uuid PRIMARY KEY NOT NULL,
	"passenger_lastname" varchar(50) NOT NULL,
	"passenger_name" varchar(50) NOT NULL,
	"from_station_name" varchar(100) NOT NULL,
	"to_station_name" varchar(100) NOT NULL,
	"departure_time" timestamp with time zone NOT NULL,
	"arrival_time" timestamp with time zone NOT NULL,
	CONSTRAINT "chk_snapshot_times" CHECK (arrival_time > departure_time)
);
ALTER TABLE "ticket_segment" RENAME COLUMN "from_station_id" TO "from_stop_id";
ALTER TABLE "ticket_segment" RENAME COLUMN "to_station_id" TO "to_stop_id";
ALTER TABLE "ticket_segment" DROP CONSTRAINT "chk_ticket_times";
ALTER TABLE "ticket_segment" DROP CONSTRAINT "chk_ticket_stations";
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_from_station_id_fkey";
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_to_station_id_fkey";
ALTER TABLE "ticket_snapshot" ADD CONSTRAINT "ticket_snapshot_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "public"."ticket_segment"("ticket_id") ON DELETE restrict ON UPDATE no action;
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_from_stop_id_fkey" FOREIGN KEY ("from_stop_id") REFERENCES "public"."stops"("stop_id") ON DELETE restrict ON UPDATE no action;
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_to_stop_id_fkey" FOREIGN KEY ("to_stop_id") REFERENCES "public"."stops"("stop_id") ON DELETE restrict ON UPDATE no action;
ALTER TABLE "ticket_segment" DROP COLUMN "passenger_lastname";
ALTER TABLE "ticket_segment" DROP COLUMN "passenger_name";
ALTER TABLE "ticket_segment" DROP COLUMN "from_station_name";
ALTER TABLE "ticket_segment" DROP COLUMN "to_station_name";
ALTER TABLE "ticket_segment" DROP COLUMN "departure_time";
ALTER TABLE "ticket_segment" DROP COLUMN "arrival_time";
ALTER TABLE "ticket_segment" ADD CONSTRAINT "chk_ticket_stops" CHECK (from_stop_id <> to_stop_id);
```

---

### 1.5. Оновлення зв’язків у `src/db/relations.ts`

Для підтримки реляційних запитів Drizzle (`db.query.*.findMany({ with: ... })`) додано зв’язки `ordersRelations`, `ticketSnapshotRelations`, `routeDaysRelations` та оновлено `usersRelations`, `routesRelations`, `stopsRelations`, `ticketSegmentRelations`:

```ts
export const ordersRelations = relations(orders, ({ one, many }) => ({
	user: one(users, {
		fields: [orders.userId],
		references: [users.userId],
	}),
	ticketSegments: many(ticketSegment),
}));

export const ticketSnapshotRelations = relations(ticketSnapshot, ({ one }) => ({
	ticketSegment: one(ticketSegment, {
		fields: [ticketSnapshot.ticketId],
		references: [ticketSegment.ticketId],
	}),
}));

export const routeDaysRelations = relations(routeDays, ({ one }) => ({
	route: one(routes, {
		fields: [routeDays.routeId],
		references: [routes.routeId],
	}),
}));
```

---

## 2. Застосування міграцій та перевірка через Drizzle Client

### 2.1. Застосування міграцій на чисту БД

```bash
pnpm --dir backend db:migrate
```

Результат:
```text
Using 'pg' driver for database querying
[✓] migrations applied successfully!
```

### 2.2. Вставка та реляційна вибірка через Drizzle Client (`check-migrations.ts`)

Скрипт [check-migrations.ts](check-migrations.ts) створює тестовий ланцюжок записів (`users`, `passengers`, `stations`, `routes` + `route_days`, `carriage_type_list`, `carriages`, `seat_templates_list`, `stops`, `trips`, `orders`, `ticket_segment`, `ticket_snapshot`) і перевіряє реляційні запити `db.query.routes.findMany` та `db.query.orders.findMany`.

Запуск:
```bash
pnpm --dir backend exec tsx check-migrations.ts
```

Вивід терміналу:
```json
Routes with route_days & stops:
[
  {
    "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
    "routeName": "Київ — Львів",
    "baseSegmentPrice": 50,
    "routeNumber": "743К",
    "routeStatus": "ACTIVE",
    "trainType": "INTERCITY",
    "routeDays": [
      {
        "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
        "dayOfWeek": "MONDAY"
      },
      {
        "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
        "dayOfWeek": "FRIDAY"
      }
    ],
    "stops": [
      {
        "stopId": "01a25406-7220-74b1-9f23-23389f21bcf2",
        "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
        "stationId": "01a25406-7204-79c0-a389-9a3e12a3fc3d",
        "arrivalOffsetMinutes": 0,
        "departureOffsetMinutes": 0,
        "stopOrder": 1
      },
      {
        "stopId": "01a25406-7221-7026-8c75-faa445a89de0",
        "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
        "stationId": "01a25406-7205-719e-8f22-196a6fe8ab64",
        "arrivalOffsetMinutes": 140,
        "departureOffsetMinutes": 145,
        "stopOrder": 2
      }
    ]
  }
]
Orders with user, ticket_segment, stops & snapshot:
[
  {
    "orderId": "01a25406-722c-7020-bc03-aee12248c658",
    "userId": "01a25406-71f3-7df9-b0f3-5b3d58a6c7f3",
    "paymentTransactionId": null,
    "createdAt": "2026-12-08 05:00:38.315419+00",
    "holdExpiresAt": "2026-12-08 05:10:38.315419+00",
    "paidAt": null,
    "user": {
      "userId": "01a25406-71f3-7df9-b0f3-5b3d58a6c7f3",
      "userName": "demo_passenger",
      "hashedPassword": "hashed_password_placeholder",
      "email": "demo.passenger@example.com",
      "userRole": "PASSENGER"
    },
    "ticketSegments": [
      {
        "ticketId": "01a25406-7230-741c-ac11-07a862bcfdfc",
        "orderId": "01a25406-722c-7020-bc03-aee12248c658",
        "passengerId": "01a25406-71fe-7a52-a65a-2ce6499da88b",
        "tripId": "01a25406-7226-7e97-a4b4-e4557904b6df",
        "carriageId": "01a25406-7217-721c-96dc-cf047623b992",
        "seatId": "01a25406-721b-7c65-b522-a8bc77fe4c70",
        "fromStopId": "01a25406-7220-74b1-9f23-23389f21bcf2",
        "toStopId": "01a25406-7221-7026-8c75-faa445a89de0",
        "fromStopOrder": 1,
        "toStopOrder": 2,
        "ticketStatus": "HELD",
        "price": 24000,
        "cancelledAt": null,
        "boardedAt": null,
        "pdfUrl": null,
        "ticketSnapshot": {
          "ticketId": "01a25406-7230-741c-ac11-07a862bcfdfc",
          "passengerLastname": "Коваленко",
          "passengerName": "Іван",
          "fromStationName": "Київ-Пасажирський",
          "toStationName": "Львів-Головний",
          "departureTime": "2026-12-10T06:00:00+00:00",
          "arrivalTime": "2026-12-10T12:00:00+00:00"
        },
        "fromStop": {
          "stopId": "01a25406-7220-74b1-9f23-23389f21bcf2",
          "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
          "stationId": "01a25406-7204-79c0-a389-9a3e12a3fc3d",
          "arrivalOffsetMinutes": 0,
          "departureOffsetMinutes": 0,
          "stopOrder": 1
        },
        "toStop": {
          "stopId": "01a25406-7221-7026-8c75-faa445a89de0",
          "routeId": "01a25406-7208-7d82-b99e-21ba5cd570e6",
          "stationId": "01a25406-7205-719e-8f22-196a6fe8ab64",
          "arrivalOffsetMinutes": 140,
          "departureOffsetMinutes": 145,
          "stopOrder": 2
        }
      }
    ]
  }
]
```

---

## 3. Підтвердження у Drizzle Studio

### 3.1. Загальна ER-схема та таблиця історії міграцій (`drizzle.__drizzle_migrations`)
![Фінальна ER-схема після міграції](screenshots/schema_erd.png)

### 3.2. Оновлена структура `carriage_type_list` (без `number_of_seats`)
![Структура carriage_type_list](screenshots/carriage_type_list_structure.png)

### 3.3. Дані у нових та змінених таблицях (`orders`, `route_days`, `ticket_segment`, `ticket_snapshot`)
![Дані у таблиці orders](screenshots/orders_data.png)
![Дані у таблиці route_days](screenshots/route_days_data.png)
![Дані у таблиці ticket_segment](screenshots/ticket_segment_data.png)
![Дані у таблиці ticket_snapshot](screenshots/ticket_snapshot_data.png)