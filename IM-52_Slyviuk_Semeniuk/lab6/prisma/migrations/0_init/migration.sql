-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "booking" (
    "booking_id" SERIAL NOT NULL,
    "client_id" INTEGER NOT NULL,
    "class_id" INTEGER NOT NULL,
    "booked_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" VARCHAR(10) NOT NULL,

    CONSTRAINT "booking_pkey" PRIMARY KEY ("booking_id")
);

-- CreateTable
CREATE TABLE "client" (
    "client_id" SERIAL NOT NULL,
    "first_name" VARCHAR(50) NOT NULL,
    "last_name" VARCHAR(50) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,
    "email" VARCHAR(100) NOT NULL,
    "birth_date" DATE,
    "registration_date" DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT "client_pkey" PRIMARY KEY ("client_id")
);

-- CreateTable
CREATE TABLE "club" (
    "club_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "city" VARCHAR(50) NOT NULL,
    "address" VARCHAR(200) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,

    CONSTRAINT "club_pkey" PRIMARY KEY ("club_id")
);

-- CreateTable
CREATE TABLE "groupclass" (
    "class_id" SERIAL NOT NULL,
    "trainer_id" INTEGER NOT NULL,
    "name" VARCHAR(50) NOT NULL,
    "start_time" TIMESTAMP(6) NOT NULL,
    "duration_minutes" SMALLINT NOT NULL,
    "max_participants" SMALLINT NOT NULL,

    CONSTRAINT "groupclass_pkey" PRIMARY KEY ("class_id")
);

-- CreateTable
CREATE TABLE "membership" (
    "membership_id" SERIAL NOT NULL,
    "client_id" INTEGER NOT NULL,
    "tariff_id" INTEGER NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,

    CONSTRAINT "membership_pkey" PRIMARY KEY ("membership_id")
);

-- CreateTable
CREATE TABLE "payment" (
    "payment_id" SERIAL NOT NULL,
    "membership_id" INTEGER NOT NULL,
    "amount" DECIMAL(8,2) NOT NULL,
    "payment_date" DATE NOT NULL,
    "method" VARCHAR(10) NOT NULL,

    CONSTRAINT "payment_pkey" PRIMARY KEY ("payment_id")
);

-- CreateTable
CREATE TABLE "tariff" (
    "tariff_id" SERIAL NOT NULL,
    "club_id" INTEGER NOT NULL,
    "type" VARCHAR(20) NOT NULL,
    "price" DECIMAL(8,2) NOT NULL,

    CONSTRAINT "tariff_pkey" PRIMARY KEY ("tariff_id")
);

-- CreateTable
CREATE TABLE "trainer" (
    "trainer_id" SERIAL NOT NULL,
    "club_id" INTEGER NOT NULL,
    "first_name" VARCHAR(50) NOT NULL,
    "last_name" VARCHAR(50) NOT NULL,
    "specialization" VARCHAR(50) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,

    CONSTRAINT "trainer_pkey" PRIMARY KEY ("trainer_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "booking_client_id_class_id_key" ON "booking"("client_id", "class_id");

-- CreateIndex
CREATE UNIQUE INDEX "client_phone_key" ON "client"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "client_email_key" ON "client"("email");

-- CreateIndex
CREATE UNIQUE INDEX "tariff_club_id_type_key" ON "tariff"("club_id", "type");

-- CreateIndex
CREATE UNIQUE INDEX "trainer_phone_key" ON "trainer"("phone");

-- AddForeignKey
ALTER TABLE "booking" ADD CONSTRAINT "booking_class_id_fkey" FOREIGN KEY ("class_id") REFERENCES "groupclass"("class_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "booking" ADD CONSTRAINT "booking_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "client"("client_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "groupclass" ADD CONSTRAINT "groupclass_trainer_id_fkey" FOREIGN KEY ("trainer_id") REFERENCES "trainer"("trainer_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "membership" ADD CONSTRAINT "membership_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "client"("client_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "membership" ADD CONSTRAINT "membership_tariff_id_fkey" FOREIGN KEY ("tariff_id") REFERENCES "tariff"("tariff_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payment" ADD CONSTRAINT "payment_membership_id_fkey" FOREIGN KEY ("membership_id") REFERENCES "membership"("membership_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tariff" ADD CONSTRAINT "tariff_club_id_fkey" FOREIGN KEY ("club_id") REFERENCES "club"("club_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "trainer" ADD CONSTRAINT "trainer_club_id_fkey" FOREIGN KEY ("club_id") REFERENCES "club"("club_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

