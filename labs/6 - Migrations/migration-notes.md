# Звіт щодо всіх міграцій

## 1. 20261203103518_initial_migration
Це папка початкової міграції, за якої створюються усі таблиця та enum типи.
### sql: 
-- CreateEnum
CREATE TYPE "driverstatus" AS ENUM ('AVAILABLE', 'BUSY', 'OFFLINE');

-- CreateEnum
CREATE TYPE "paymentmethod" AS ENUM ('CASH', 'CARD');

-- CreateEnum
CREATE TYPE "paymentstatus" AS ENUM ('PENDING', 'COMPLETED', 'FAILED');

-- CreateEnum
CREATE TYPE "ridestatus" AS ENUM ('REQUESTED', 'ACCEPTED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');

-- CreateTable
CREATE TABLE "car" (
    "car_id" SERIAL NOT NULL,
    "car_class_id" INTEGER NOT NULL,
    "model_id" INTEGER NOT NULL,
    "license_plate" VARCHAR(15) NOT NULL,
    "color" VARCHAR(30) NOT NULL,

    CONSTRAINT "car_pkey" PRIMARY KEY ("car_id")
);

-- CreateTable
CREATE TABLE "car_class" (
    "car_class_id" SERIAL NOT NULL,
    "car_class_name" VARCHAR(50) NOT NULL,
    "base_fare" DECIMAL(10,2) NOT NULL,
    "price_per_km" DECIMAL(10,2) NOT NULL,
    "price_per_minute" DECIMAL(10,2) NOT NULL,

    CONSTRAINT "car_class_pkey" PRIMARY KEY ("car_class_id")
);

-- CreateTable
CREATE TABLE "car_make" (
    "make_id" SERIAL NOT NULL,
    "make_name" VARCHAR(50) NOT NULL,

    CONSTRAINT "car_make_pkey" PRIMARY KEY ("make_id")
);

-- CreateTable
CREATE TABLE "car_model" (
    "model_id" SERIAL NOT NULL,
    "make_id" INTEGER NOT NULL,
    "model_name" VARCHAR(50) NOT NULL,

    CONSTRAINT "car_model_pkey" PRIMARY KEY ("model_id")
);

-- CreateTable
CREATE TABLE "driver" (
    "driver_id" SERIAL NOT NULL,
    "first_name" VARCHAR(50) NOT NULL,
    "last_name" VARCHAR(50) NOT NULL,
    "phone_number" VARCHAR(15) NOT NULL,
    "email" VARCHAR(100) NOT NULL,
    "license_number" VARCHAR(30) NOT NULL,
    "rating" DECIMAL(3,2),
    "status" "driverstatus" NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "driver_pkey" PRIMARY KEY ("driver_id")
);

-- CreateTable
CREATE TABLE "location" (
    "location_id" SERIAL NOT NULL,
    "address" TEXT NOT NULL,

    CONSTRAINT "location_pkey" PRIMARY KEY ("location_id")
);

-- CreateTable
CREATE TABLE "passenger" (
    "passenger_id" SERIAL NOT NULL,
    "first_name" VARCHAR(50) NOT NULL,
    "last_name" VARCHAR(50) NOT NULL,
    "phone_number" VARCHAR(15) NOT NULL,
    "email" VARCHAR(100) NOT NULL,
    "rating" DECIMAL(3,2),
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "passenger_pkey" PRIMARY KEY ("passenger_id")
);

-- CreateTable
CREATE TABLE "payment" (
    "payment_id" SERIAL NOT NULL,
    "ride_id" INTEGER NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "payment_method" "paymentmethod" NOT NULL,
    "status" "paymentstatus" NOT NULL,
    "transaction_reference" VARCHAR(255),
    "transaction_time" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payment_pkey" PRIMARY KEY ("payment_id")
);

-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "ride_id" INTEGER NOT NULL,
    "author_type" VARCHAR(20) NOT NULL,
    "rating" SMALLINT NOT NULL,
    "review_comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- CreateTable
CREATE TABLE "ride" (
    "ride_id" SERIAL NOT NULL,
    "passenger_id" INTEGER NOT NULL,
    "requested_car_class_id" INTEGER NOT NULL,
    "driver_id" INTEGER,
    "car_id" INTEGER,
    "pickup_location_id" INTEGER NOT NULL,
    "dropoff_location_id" INTEGER NOT NULL,
    "status" "ridestatus" NOT NULL,
    "distance_km" DECIMAL(6,2),
    "price" DECIMAL(10,2) NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "accepted_at" TIMESTAMP(6),
    "started_at" TIMESTAMP(6),
    "finished_at" TIMESTAMP(6),
    "cancelled_at" TIMESTAMP(6),

    CONSTRAINT "ride_pkey" PRIMARY KEY ("ride_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "car_license_plate_key" ON "car"("license_plate");

-- CreateIndex
CREATE UNIQUE INDEX "car_class_car_class_name_key" ON "car_class"("car_class_name");

-- CreateIndex
CREATE UNIQUE INDEX "car_make_make_name_key" ON "car_make"("make_name");

-- CreateIndex
CREATE UNIQUE INDEX "car_model_make_id_model_name_key" ON "car_model"("make_id", "model_name");

-- CreateIndex
CREATE UNIQUE INDEX "driver_phone_number_key" ON "driver"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "driver_email_key" ON "driver"("email");

-- CreateIndex
CREATE UNIQUE INDEX "driver_license_number_key" ON "driver"("license_number");

-- CreateIndex
CREATE UNIQUE INDEX "location_address_key" ON "location"("address");

-- CreateIndex
CREATE UNIQUE INDEX "passenger_phone_number_key" ON "passenger"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "passenger_email_key" ON "passenger"("email");

-- CreateIndex
CREATE UNIQUE INDEX "review_ride_id_author_type_key" ON "review"("ride_id", "author_type");

-- AddForeignKey
ALTER TABLE "car" ADD CONSTRAINT "car_car_class_id_fkey" FOREIGN KEY ("car_class_id") REFERENCES "car_class"("car_class_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "car" ADD CONSTRAINT "car_model_id_fkey" FOREIGN KEY ("model_id") REFERENCES "car_model"("model_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "car_model" ADD CONSTRAINT "car_model_make_id_fkey" FOREIGN KEY ("make_id") REFERENCES "car_make"("make_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payment" ADD CONSTRAINT "payment_ride_id_fkey" FOREIGN KEY ("ride_id") REFERENCES "ride"("ride_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_ride_id_fkey" FOREIGN KEY ("ride_id") REFERENCES "ride"("ride_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ride" ADD CONSTRAINT "ride_car_id_fkey" FOREIGN KEY ("car_id") REFERENCES "car"("car_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ride" ADD CONSTRAINT "ride_driver_id_fkey" FOREIGN KEY ("driver_id") REFERENCES "driver"("driver_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ride" ADD CONSTRAINT "ride_dropoff_location_id_fkey" FOREIGN KEY ("dropoff_location_id") REFERENCES "location"("location_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ride" ADD CONSTRAINT "ride_passenger_id_fkey" FOREIGN KEY ("passenger_id") REFERENCES "passenger"("passenger_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ride" ADD CONSTRAINT "ride_pickup_location_id_fkey" FOREIGN KEY ("pickup_location_id") REFERENCES "location"("location_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ride" ADD CONSTRAINT "ride_requested_car_class_id_fkey" FOREIGN KEY ("requested_car_class_id") REFERENCES "car_class"("car_class_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

## 2. 20261203104651_add_driver_document_table
Створення нової таблиці Driver_document для кожного водія.
### Схема до:
model driver {
  driver_id      Int          @id @default(autoincrement())
  first_name     String       @db.VarChar(50)
  last_name      String       @db.VarChar(50)
  phone_number   String       @unique @db.VarChar(15)
  email          String       @unique @db.VarChar(100)
  license_number String       @unique @db.VarChar(30)
  rating         Decimal?     @db.Decimal(3, 2)
  status         driverstatus
  created_at     DateTime?    @default(now()) @db.Timestamp(6)
  ride           ride[]
}
### Схема після:
model driver {
  driver_id      Int          @id @default(autoincrement())
  first_name     String       @db.VarChar(50)
  last_name      String       @db.VarChar(50)
  phone_number   String       @unique @db.VarChar(15)
  email          String       @unique @db.VarChar(100)
  license_number String       @unique @db.VarChar(30)
  rating         Decimal?     @db.Decimal(3, 2)
  status         driverstatus
  created_at     DateTime?    @default(now()) @db.Timestamp(6)
  ride           ride[]
  driver_document driver_document[]
}

model driver_document {
  document_id     Int       @id @default(autoincrement())
  driver_id       Int
  document_type   String    @db.VarChar(50)
  document_number String    @db.VarChar(50)
  expires_at      DateTime? @db.Date
  driver          driver    @relation(fields: [driver_id], references: [driver_id], onDelete: Cascade)

  @@unique([driver_id, document_type])
}

### sql:

-- CreateTable
CREATE TABLE "driver_document" (
    "document_id" SERIAL NOT NULL,
    "driver_id" INTEGER NOT NULL,
    "document_type" VARCHAR(50) NOT NULL,
    "document_number" VARCHAR(50) NOT NULL,
    "expires_at" DATE,

    CONSTRAINT "driver_document_pkey" PRIMARY KEY ("document_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "driver_document_driver_id_document_type_key" ON "driver_document"("driver_id", "document_type");

-- AddForeignKey
ALTER TABLE "driver_document" ADD CONSTRAINT "driver_document_driver_id_fkey" FOREIGN KEY ("driver_id") REFERENCES "driver"("driver_id") ON DELETE CASCADE ON UPDATE CASCADE;

## 3. 20261203104953_add_passenger_is_blocked
Додавання можливості блокувати пасажира за допомогою прапорця isBlocked.
### Схема до:
model passenger {
  passenger_id Int       @id @default(autoincrement())
  first_name   String    @db.VarChar(50)
  last_name    String    @db.VarChar(50)
  phone_number String    @unique @db.VarChar(15)
  email        String    @unique @db.VarChar(100)
  rating       Decimal?  @db.Decimal(3, 2)
  created_at   DateTime? @default(now()) @db.Timestamp(6)
  ride         ride[]
}
### Схема після:
model passenger {
  passenger_id Int       @id @default(autoincrement())
  first_name   String    @db.VarChar(50)
  last_name    String    @db.VarChar(50)
  phone_number String    @unique @db.VarChar(15)
  email        String    @unique @db.VarChar(100)
  rating       Decimal?  @db.Decimal(3, 2)
  created_at   DateTime? @default(now()) @db.Timestamp(6)
  ride         ride[]
  isBlocked Boolean @default(false)
}
### sql:
-- AlterTable
ALTER TABLE "passenger" ADD COLUMN     "isBlocked" BOOLEAN NOT NULL DEFAULT false;

## 4. 20261203105144_drop_document_number_from_driver_document_table
Видалення стовпця document_number з таблиці driver_document.
### Схема до:
model driver_document {
  document_id Int @id @default(autoincrement())
  driver_id Int
  document_type String @db.VarChar(50)
  document_number String @db.VarChar(50)
  expires_at DateTime? @db.Date
  driver driver @relation(fields: [driver_id], references: [driver_id], onDelete: Cascade)

  @@unique([driver_id, document_type])
}
### Схема після:
model driver_document {
  document_id Int @id @default(autoincrement())
  driver_id Int
  document_type String @db.VarChar(50)
  expires_at DateTime? @db.Date
  driver driver @relation(fields: [driver_id], references: [driver_id], onDelete: Cascade)

  @@unique([driver_id, document_type])
}
### sql:
/*
  Warnings:

  - You are about to drop the column `document_number` on the `driver_document` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "driver_document" DROP COLUMN "document_number";

## 5. Заповнення таблиць тестовими даними у файлі seed.ts

import "dotenv/config";
import { PrismaClient } from "./generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

async function main() {
  await prisma.$connect();
  const classes = await prisma.car_class.createManyAndReturn({
    data: [
      { car_class_name: "Economy", base_fare: 40, price_per_km: 8, price_per_minute: 1.5 },
      { car_class_name: "Comfort", base_fare: 60, price_per_km: 11, price_per_minute: 2 },
      { car_class_name: "Business", base_fare: 100, price_per_km: 16, price_per_minute: 3 },
    ],
  });

  const makes = await prisma.car_make.createManyAndReturn({
    data: [{ make_name: "Toyota" }, { make_name: "Skoda" }, { make_name: "Hyundai" }],
  });

  const models = await prisma.car_model.createManyAndReturn({
    data: [
      { make_id: makes[0].make_id, model_name: "Camry" },
      { make_id: makes[1].make_id, model_name: "Octavia" },
      { make_id: makes[2].make_id, model_name: "Elantra" },
    ],
  });

  const locations = await prisma.location.createManyAndReturn({
    data: [
      { address: "вул. Хрещатик, 1, Київ" },
      { address: "просп. Перемоги, 37, Київ" },
      { address: "вул. Саксаганського, 12, Київ" },
    ],
  });

  
  const drivers = await prisma.driver.createManyAndReturn({
    data: [
      { first_name: "Іван", last_name: "Мельник", phone_number: "+380501110001", email: "ivan.melnyk@example.com", license_number: "KV100001", rating: 4.8, status: "AVAILABLE" },
      { first_name: "Олег", last_name: "Коваль", phone_number: "+380501110002", email: "oleg.koval@example.com", license_number: "KV100002", rating: 4.5, status: "BUSY" },
      { first_name: "Максим", last_name: "Бондар", phone_number: "+380501110003", email: "maksym.bondar@example.com", license_number: "KV100003", rating: 4.9, status: "OFFLINE" },
    ],
  });

  const passengers = await prisma.passenger.createManyAndReturn({
    data: [
      { first_name: "Анна", last_name: "Шевчук", phone_number: "+380671110001", email: "anna.shevchuk@example.com", rating: 4.7 },
      { first_name: "Марія", last_name: "Ткаченко", phone_number: "+380671110002", email: "maria.tkachenko@example.com", rating: 4.9 },
      { first_name: "Дмитро", last_name: "Лисенко", phone_number: "+380671110003", email: "dmytro.lysenko@example.com", rating: 4.2, isBlocked: true },
    ],
  });

  const cars = await prisma.car.createManyAndReturn({
    data: [
      { car_class_id: classes[0].car_class_id, model_id: models[0].model_id, license_plate: "AA1111KK", color: "white" },
      { car_class_id: classes[1].car_class_id, model_id: models[1].model_id, license_plate: "AA2222KK", color: "black" },
      { car_class_id: classes[2].car_class_id, model_id: models[2].model_id, license_plate: "AA3333KK", color: "silver" },
    ],
  });

  await prisma.driver_document.createMany({
    data: [
      { driver_id: drivers[0].driver_id, document_type: "passport", expires_at: new Date("2030-05-01") },
      { driver_id: drivers[1].driver_id, document_type: "driver_license", expires_at: new Date("2029-09-15") },
      { driver_id: drivers[2].driver_id, document_type: "insurance", expires_at: new Date("2027-12-31") },
    ],
  });

  
  const rides = await prisma.ride.createManyAndReturn({
    data: [
      {
        passenger_id: passengers[0].passenger_id,
        requested_car_class_id: classes[0].car_class_id,
        driver_id: drivers[0].driver_id,
        car_id: cars[0].car_id,
        pickup_location_id: locations[0].location_id,
        dropoff_location_id: locations[1].location_id,
        status: "COMPLETED",
        distance_km: 8.5,
        price: 108,
        accepted_at: new Date("2026-12-03T09:01:00Z"),
        started_at: new Date("2026-12-03T09:05:00Z"),
        finished_at: new Date("2026-12-03T09:25:00Z"),
      },
      {
        passenger_id: passengers[1].passenger_id,
        requested_car_class_id: classes[1].car_class_id,
        driver_id: drivers[1].driver_id,
        car_id: cars[1].car_id,
        pickup_location_id: locations[1].location_id,
        dropoff_location_id: locations[2].location_id,
        status: "COMPLETED",
        distance_km: 5.2,
        price: 130,
        accepted_at: new Date("2026-12-03T10:01:00Z"),
        started_at: new Date("2026-12-03T10:06:00Z"),
        finished_at: new Date("2026-12-03T10:20:00Z"),
      },
      {
        passenger_id: passengers[2].passenger_id,
        requested_car_class_id: classes[2].car_class_id,
        pickup_location_id: locations[2].location_id,
        dropoff_location_id: locations[0].location_id,
        status: "REQUESTED",
        price: 150,
      },
    ],
  });

  
  await prisma.payment.createMany({
    data: [
      { ride_id: rides[0].ride_id, amount: 108, payment_method: "CARD", status: "COMPLETED", transaction_reference: "TX-0001" },
      { ride_id: rides[1].ride_id, amount: 130, payment_method: "CASH", status: "COMPLETED" },
      { ride_id: rides[2].ride_id, amount: 150, payment_method: "CARD", status: "PENDING", transaction_reference: "TX-0003" },
    ],
  });

  await prisma.review.createMany({
    data: [
      { ride_id: rides[0].ride_id, author_type: "PASSENGER", rating: 5, review_comment: "Чудова поїздка!" },
      { ride_id: rides[0].ride_id, author_type: "DRIVER", rating: 5, review_comment: "Приємний пасажир" },
      { ride_id: rides[1].ride_id, author_type: "PASSENGER", rating: 4 },
    ],
  });

  console.log("Seed завершено");
}

main()
  .catch((e) => {
    console.error("Помилка seed:", e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());

## 6. Перевірка за допомогою Prisma Client

### файл queries.ts:

import "dotenv/config";
import { PrismaClient } from "./generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

async function main() {

  const driversWithDocs = await prisma.driver.findMany({
    select: {
      driver_id: true,
      first_name: true,
      last_name: true,
      driver_document: {
        select: { document_type: true, expires_at: true },
      },
    },
  });
  console.log("Водії з документами:", JSON.stringify(driversWithDocs, null, 2));

  const expiring2027 = await prisma.driver_document.findMany({
    where: {
      expires_at: {
        gte: new Date("2027-01-01"),
        lt: new Date("2028-01-01"),
      },
    },
  });
  console.log("документи, які закінчуються в 2027:", expiring2027);

  
  const blockedPassengers = await prisma.passenger.findMany({
    where: { isBlocked: true },
    select: { passenger_id: true, first_name: true, isBlocked: true },
  });
  console.log("Заблоковані пасажири:", blockedPassengers);

  const activePassengers = await prisma.passenger.count({
    where: { isBlocked: false },
  });
  console.log("Кількість активних пасажирів:", activePassengers);
}

main()
  .catch((e) => {
    console.error("Помилка виконання запитів:", e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
### вивід терміналу:
Водії з документами: [
  {
    "driver_id": 1,
    "first_name": "Pavlo",
    "last_name": "Shevchenko",
    "driver_document": []
  },
  {
    "driver_id": 2,
    "first_name": "Іван",
    "last_name": "Мельник",
    "driver_document": [
      {
        "document_type": "passport",
        "expires_at": "2030-05-01T00:00:00.000Z"
      }
    ]
  },
  {
    "driver_id": 3,
    "first_name": "Олег",
    "last_name": "Коваль",
    "driver_document": [
      {
        "document_type": "driver_license",
        "expires_at": "2029-09-15T00:00:00.000Z"
      }
    ]
  },
  {
    "driver_id": 4,
    "first_name": "Максим",
    "last_name": "Бондар",
    "driver_document": [
      {
        "document_type": "insurance",
        "expires_at": "2027-12-31T00:00:00.000Z"
      }
    ]
  }
]
документи, які закінчуються в 2027: [
  {
    document_id: 3,
    driver_id: 4,
    document_type: 'insurance',
    expires_at: 2027-12-31T00:00:00.000Z
  }
]
Заблоковані пасажири: [ { passenger_id: 3, first_name: 'Дмитро', isBlocked: true } ]
Кількість активних пасажирів: 2

### Скрін призми студіо
![скрін призми студіо](prisma-studio.png)