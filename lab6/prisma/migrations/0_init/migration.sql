-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "client" (
    "client_id" SERIAL NOT NULL,
    "last_name" VARCHAR(50) NOT NULL,
    "first_name" VARCHAR(50) NOT NULL,
    "middle_name" VARCHAR(50),
    "phone" VARCHAR(20) NOT NULL,
    "email" VARCHAR(100),
    "birth_date" DATE NOT NULL,
    "registered_at" DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT "client_pkey" PRIMARY KEY ("client_id")
);

-- CreateTable
CREATE TABLE "computer" (
    "computer_id" SERIAL NOT NULL,
    "zone_id" INTEGER NOT NULL,
    "inventory_number" VARCHAR(20) NOT NULL,
    "status" VARCHAR(20) NOT NULL DEFAULT 'working',

    CONSTRAINT "computer_pkey" PRIMARY KEY ("computer_id")
);

-- CreateTable
CREATE TABLE "computer_game" (
    "computer_id" INTEGER NOT NULL,
    "game_id" INTEGER NOT NULL,
    "installed_at" DATE NOT NULL DEFAULT CURRENT_DATE,
    "version" VARCHAR(20),

    CONSTRAINT "computer_game_pkey" PRIMARY KEY ("computer_id","game_id")
);

-- CreateTable
CREATE TABLE "game" (
    "game_id" SERIAL NOT NULL,
    "title" VARCHAR(100) NOT NULL,
    "genre" VARCHAR(50) NOT NULL,
    "age_rating" INTEGER NOT NULL,

    CONSTRAINT "game_pkey" PRIMARY KEY ("game_id")
);

-- CreateTable
CREATE TABLE "gaming_session" (
    "session_id" SERIAL NOT NULL,
    "client_id" INTEGER NOT NULL,
    "computer_id" INTEGER NOT NULL,
    "tariff_id" INTEGER NOT NULL,
    "started_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "ended_at" TIMESTAMP(6),
    "hourly_price_at_start" DECIMAL(8,2) NOT NULL,

    CONSTRAINT "gaming_session_pkey" PRIMARY KEY ("session_id")
);

-- CreateTable
CREATE TABLE "product" (
    "product_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "category" VARCHAR(50) NOT NULL,
    "price" DECIMAL(8,2) NOT NULL,
    "stock_quantity" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "product_pkey" PRIMARY KEY ("product_id")
);

-- CreateTable
CREATE TABLE "session_product" (
    "session_id" INTEGER NOT NULL,
    "product_id" INTEGER NOT NULL,
    "quantity" INTEGER NOT NULL,
    "price_at_sale" DECIMAL(8,2) NOT NULL,

    CONSTRAINT "session_product_pkey" PRIMARY KEY ("session_id","product_id")
);

-- CreateTable
CREATE TABLE "tariff" (
    "tariff_id" SERIAL NOT NULL,
    "zone_id" INTEGER NOT NULL,
    "name" VARCHAR(50) NOT NULL,
    "price_per_hour" DECIMAL(8,2) NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "tariff_pkey" PRIMARY KEY ("tariff_id")
);

-- CreateTable
CREATE TABLE "zone" (
    "zone_id" SERIAL NOT NULL,
    "name" VARCHAR(50) NOT NULL,
    "description" TEXT,
    "cpu" VARCHAR(50) NOT NULL,
    "gpu" VARCHAR(50) NOT NULL,
    "ram_gb" INTEGER NOT NULL,

    CONSTRAINT "zone_pkey" PRIMARY KEY ("zone_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "client_phone_key" ON "client"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "client_email_key" ON "client"("email");

-- CreateIndex
CREATE UNIQUE INDEX "computer_inventory_number_key" ON "computer"("inventory_number");

-- CreateIndex
CREATE UNIQUE INDEX "game_title_key" ON "game"("title");

-- CreateIndex
CREATE UNIQUE INDEX "product_name_key" ON "product"("name");

-- CreateIndex
CREATE UNIQUE INDEX "uq_tariff_zone_name" ON "tariff"("zone_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "zone_name_key" ON "zone"("name");

-- AddForeignKey
ALTER TABLE "computer" ADD CONSTRAINT "computer_zone_id_fkey" FOREIGN KEY ("zone_id") REFERENCES "zone"("zone_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "computer_game" ADD CONSTRAINT "computer_game_computer_id_fkey" FOREIGN KEY ("computer_id") REFERENCES "computer"("computer_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "computer_game" ADD CONSTRAINT "computer_game_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "game"("game_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "gaming_session" ADD CONSTRAINT "gaming_session_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "client"("client_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "gaming_session" ADD CONSTRAINT "gaming_session_computer_id_fkey" FOREIGN KEY ("computer_id") REFERENCES "computer"("computer_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "gaming_session" ADD CONSTRAINT "gaming_session_tariff_id_fkey" FOREIGN KEY ("tariff_id") REFERENCES "tariff"("tariff_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "session_product" ADD CONSTRAINT "session_product_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "product"("product_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "session_product" ADD CONSTRAINT "session_product_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "gaming_session"("session_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tariff" ADD CONSTRAINT "tariff_zone_id_fkey" FOREIGN KEY ("zone_id") REFERENCES "zone"("zone_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

