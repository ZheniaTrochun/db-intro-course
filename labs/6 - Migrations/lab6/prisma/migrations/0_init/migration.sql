-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "characteristic" (
    "characteristic_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "unit" VARCHAR(30),

    CONSTRAINT "characteristic_pkey" PRIMARY KEY ("characteristic_id")
);

-- CreateTable
CREATE TABLE "item" (
    "item_id" SERIAL NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "class_id" INTEGER NOT NULL,

    CONSTRAINT "item_pkey" PRIMARY KEY ("item_id")
);

-- CreateTable
CREATE TABLE "item_characteristic" (
    "item_id" INTEGER NOT NULL,
    "characteristic_id" INTEGER NOT NULL,
    "char_value" VARCHAR(255) NOT NULL,

    CONSTRAINT "pk_item_characteristic" PRIMARY KEY ("item_id","characteristic_id")
);

-- CreateTable
CREATE TABLE "item_class" (
    "class_id" SERIAL NOT NULL,
    "class_name" VARCHAR(100) NOT NULL,
    "category" VARCHAR(50) NOT NULL,

    CONSTRAINT "item_class_pkey" PRIMARY KEY ("class_id")
);

-- CreateTable
CREATE TABLE "match" (
    "match_id" SERIAL NOT NULL,
    "server_id" INTEGER NOT NULL,
    "match_date" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "duration" INTEGER NOT NULL,

    CONSTRAINT "match_pkey" PRIMARY KEY ("match_id")
);

-- CreateTable
CREATE TABLE "match_player" (
    "match_id" INTEGER NOT NULL,
    "player_id" INTEGER NOT NULL,
    "result" VARCHAR(20) NOT NULL,
    "score" INTEGER NOT NULL DEFAULT 0,
    "resources_earned" INTEGER NOT NULL DEFAULT 0,
    "kills" INTEGER NOT NULL DEFAULT 0,
    "deaths" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "pk_match_player" PRIMARY KEY ("match_id","player_id")
);

-- CreateTable
CREATE TABLE "player" (
    "player_id" SERIAL NOT NULL,
    "server_id" INTEGER NOT NULL,
    "nickname" VARCHAR(32) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "level" INTEGER NOT NULL DEFAULT 1,
    "rating" INTEGER NOT NULL DEFAULT 1000,

    CONSTRAINT "player_pkey" PRIMARY KEY ("player_id")
);

-- CreateTable
CREATE TABLE "player_inventory" (
    "player_id" INTEGER NOT NULL,
    "item_id" INTEGER NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "item_level" INTEGER,
    "acquired_date" DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT "pk_player_inventory" PRIMARY KEY ("player_id","item_id")
);

-- CreateTable
CREATE TABLE "server" (
    "server_id" SERIAL NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "region" VARCHAR(50) NOT NULL,
    "max_capacity" INTEGER NOT NULL,

    CONSTRAINT "server_pkey" PRIMARY KEY ("server_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "characteristic_name_key" ON "characteristic"("name");

-- CreateIndex
CREATE UNIQUE INDEX "item_name_key" ON "item"("name");

-- CreateIndex
CREATE UNIQUE INDEX "item_class_class_name_key" ON "item_class"("class_name");

-- CreateIndex
CREATE UNIQUE INDEX "player_nickname_key" ON "player"("nickname");

-- CreateIndex
CREATE UNIQUE INDEX "player_email_key" ON "player"("email");

-- CreateIndex
CREATE UNIQUE INDEX "server_name_key" ON "server"("name");

-- AddForeignKey
ALTER TABLE "item" ADD CONSTRAINT "fk_item_class" FOREIGN KEY ("class_id") REFERENCES "item_class"("class_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "item_characteristic" ADD CONSTRAINT "fk_ic_characteristic" FOREIGN KEY ("characteristic_id") REFERENCES "characteristic"("characteristic_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "item_characteristic" ADD CONSTRAINT "fk_ic_item" FOREIGN KEY ("item_id") REFERENCES "item"("item_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "match" ADD CONSTRAINT "fk_match_server" FOREIGN KEY ("server_id") REFERENCES "server"("server_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "match_player" ADD CONSTRAINT "fk_mp_match" FOREIGN KEY ("match_id") REFERENCES "match"("match_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "match_player" ADD CONSTRAINT "fk_mp_player" FOREIGN KEY ("player_id") REFERENCES "player"("player_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "player" ADD CONSTRAINT "fk_player_server" FOREIGN KEY ("server_id") REFERENCES "server"("server_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "player_inventory" ADD CONSTRAINT "fk_inventory_item" FOREIGN KEY ("item_id") REFERENCES "item"("item_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "player_inventory" ADD CONSTRAINT "fk_inventory_player" FOREIGN KEY ("player_id") REFERENCES "player"("player_id") ON DELETE CASCADE ON UPDATE CASCADE;

