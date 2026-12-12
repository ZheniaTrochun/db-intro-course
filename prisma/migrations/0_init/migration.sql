-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "air_target" (
    "target_id" SERIAL NOT NULL,
    "source_id" INTEGER NOT NULL,
    "status" VARCHAR(20) NOT NULL DEFAULT 'active',
    "latitude" DECIMAL(9,6) NOT NULL,
    "longitude" DECIMAL(9,6) NOT NULL,
    "speed_kmh" INTEGER,
    "last_seen_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "target_type_id" INTEGER NOT NULL,

    CONSTRAINT "air_target_pkey" PRIMARY KEY ("target_id")
);

-- CreateTable
CREATE TABLE "alert" (
    "alert_id" SERIAL NOT NULL,
    "subscription_id" INTEGER NOT NULL,
    "target_id" INTEGER NOT NULL,
    "distance_km" DECIMAL(6,2) NOT NULL,
    "threat_level" INTEGER NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "delivery_status" VARCHAR(20) NOT NULL DEFAULT 'pending',

    CONSTRAINT "alert_pkey" PRIMARY KEY ("alert_id")
);

-- CreateTable
CREATE TABLE "city" (
    "city_id" SERIAL NOT NULL,
    "oblast_id" INTEGER NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "latitude" DECIMAL(9,6) NOT NULL,
    "longitude" DECIMAL(9,6) NOT NULL,
    "population" INTEGER,

    CONSTRAINT "city_pkey" PRIMARY KEY ("city_id")
);

-- CreateTable
CREATE TABLE "data_source" (
    "source_id" SERIAL NOT NULL,
    "name" VARCHAR(150) NOT NULL,
    "source_kind" VARCHAR(30) NOT NULL,
    "reliability" INTEGER NOT NULL DEFAULT 3,

    CONSTRAINT "data_source_pkey" PRIMARY KEY ("source_id")
);

-- CreateTable
CREATE TABLE "oblast" (
    "oblast_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "oblast_pkey" PRIMARY KEY ("oblast_id")
);

-- CreateTable
CREATE TABLE "subscription" (
    "subscription_id" SERIAL NOT NULL,
    "user_id" INTEGER NOT NULL,
    "city_id" INTEGER NOT NULL,
    "radius_km" INTEGER NOT NULL,
    "min_threat_level" INTEGER NOT NULL DEFAULT 1,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "subscription_pkey" PRIMARY KEY ("subscription_id")
);

-- CreateTable
CREATE TABLE "target_type" (
    "target_type_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "category" VARCHAR(30) NOT NULL,
    "max_speed_kmh" INTEGER,
    "weight_kg" DECIMAL(8,1),

    CONSTRAINT "target_type_pkey" PRIMARY KEY ("target_type_id")
);

-- CreateTable
CREATE TABLE "user_account" (
    "user_id" SERIAL NOT NULL,
    "full_name" VARCHAR(150) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "telegram_chat_id" VARCHAR(50),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_account_pkey" PRIMARY KEY ("user_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "uq_city_name_oblast" ON "city"("name", "oblast_id");

-- CreateIndex
CREATE UNIQUE INDEX "oblast_name_key" ON "oblast"("name");

-- CreateIndex
CREATE UNIQUE INDEX "uq_subscription_user_city" ON "subscription"("user_id", "city_id");

-- CreateIndex
CREATE UNIQUE INDEX "target_type_name_key" ON "target_type"("name");

-- CreateIndex
CREATE UNIQUE INDEX "user_account_email_key" ON "user_account"("email");

-- AddForeignKey
ALTER TABLE "air_target" ADD CONSTRAINT "air_target_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_source"("source_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "air_target" ADD CONSTRAINT "fk_air_target_type" FOREIGN KEY ("target_type_id") REFERENCES "target_type"("target_type_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "alert" ADD CONSTRAINT "alert_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscription"("subscription_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "alert" ADD CONSTRAINT "alert_target_id_fkey" FOREIGN KEY ("target_id") REFERENCES "air_target"("target_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "city" ADD CONSTRAINT "city_oblast_id_fkey" FOREIGN KEY ("oblast_id") REFERENCES "oblast"("oblast_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "subscription" ADD CONSTRAINT "subscription_city_id_fkey" FOREIGN KEY ("city_id") REFERENCES "city"("city_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "subscription" ADD CONSTRAINT "subscription_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user_account"("user_id") ON DELETE CASCADE ON UPDATE NO ACTION;

