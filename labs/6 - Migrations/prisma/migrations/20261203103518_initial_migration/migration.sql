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
