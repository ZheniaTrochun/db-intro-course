-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "armies" (
    "army_id" SERIAL NOT NULL,
    "theater_id" INTEGER NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "commander_id" INTEGER,

    CONSTRAINT "armies_pkey" PRIMARY KEY ("army_id")
);

-- CreateTable
CREATE TABLE "battle_equipment_losses" (
    "loss_id" SERIAL NOT NULL,
    "battle_id" INTEGER NOT NULL,
    "equipment_id" INTEGER NOT NULL,
    "side" VARCHAR(20) NOT NULL,
    "loss_reason" VARCHAR(20) NOT NULL,
    "quantity_lost" INTEGER NOT NULL,

    CONSTRAINT "battle_equipment_losses_pkey" PRIMARY KEY ("loss_id")
);

-- CreateTable
CREATE TABLE "battle_template_participation" (
    "battle_id" INTEGER NOT NULL,
    "template_id" INTEGER NOT NULL,
    "divisions_engaged" INTEGER NOT NULL,
    "template_manpower_lost" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "battle_template_participation_pkey" PRIMARY KEY ("battle_id","template_id")
);

-- CreateTable
CREATE TABLE "battles" (
    "battle_id" SERIAL NOT NULL,
    "army_id" INTEGER NOT NULL,
    "province_id" INTEGER NOT NULL,
    "enemy_country_id" INTEGER NOT NULL,
    "started_at" TIMESTAMP(6) NOT NULL,
    "ended_at" TIMESTAMP(6) NOT NULL,
    "combat_role" VARCHAR(20) NOT NULL,
    "outcome" VARCHAR(20) NOT NULL,
    "friendly_divisions_count" INTEGER NOT NULL,
    "enemy_divisions_count" INTEGER NOT NULL,
    "friendly_manpower_lost" INTEGER NOT NULL DEFAULT 0,
    "enemy_manpower_lost" INTEGER NOT NULL DEFAULT 0,
    "air_support_bonus" DECIMAL(4,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT "battles_pkey" PRIMARY KEY ("battle_id")
);

-- CreateTable
CREATE TABLE "commander_traits" (
    "commander_id" INTEGER NOT NULL,
    "trait_id" INTEGER NOT NULL,

    CONSTRAINT "commander_traits_pkey" PRIMARY KEY ("commander_id","trait_id")
);

-- CreateTable
CREATE TABLE "commanders" (
    "commander_id" SERIAL NOT NULL,
    "country_id" INTEGER NOT NULL,
    "full_name" VARCHAR(100) NOT NULL,
    "skill_level" INTEGER NOT NULL,

    CONSTRAINT "commanders_pkey" PRIMARY KEY ("commander_id")
);

-- CreateTable
CREATE TABLE "countries" (
    "country_id" SERIAL NOT NULL,
    "country_tag" VARCHAR(3) NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "ideology" VARCHAR(30) NOT NULL,
    "faction_id" INTEGER,

    CONSTRAINT "countries_pkey" PRIMARY KEY ("country_id")
);

-- CreateTable
CREATE TABLE "division_templates" (
    "template_id" SERIAL NOT NULL,
    "country_id" INTEGER NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "role_category" VARCHAR(30) NOT NULL,
    "combat_width" INTEGER NOT NULL,
    "manpower_size" INTEGER NOT NULL,

    CONSTRAINT "division_templates_pkey" PRIMARY KEY ("template_id")
);

-- CreateTable
CREATE TABLE "equipment_types" (
    "equipment_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "category" VARCHAR(30) NOT NULL,
    "production_cost_ic" DECIMAL(8,2) NOT NULL,
    "reliability" DECIMAL(3,2) NOT NULL DEFAULT 0.80,

    CONSTRAINT "equipment_types_pkey" PRIMARY KEY ("equipment_id")
);

-- CreateTable
CREATE TABLE "factions" (
    "faction_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "factions_pkey" PRIMARY KEY ("faction_id")
);

-- CreateTable
CREATE TABLE "provinces" (
    "province_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "terrain_type" VARCHAR(30) NOT NULL,
    "supply_hub_present" BOOLEAN NOT NULL DEFAULT false,
    "region_id" INTEGER NOT NULL,

    CONSTRAINT "provinces_pkey" PRIMARY KEY ("province_id")
);

-- CreateTable
CREATE TABLE "strategic_regions" (
    "region_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "climate" VARCHAR(30) NOT NULL,

    CONSTRAINT "strategic_regions_pkey" PRIMARY KEY ("region_id")
);

-- CreateTable
CREATE TABLE "theaters" (
    "theater_id" SERIAL NOT NULL,
    "country_id" INTEGER NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "priority_level" VARCHAR(20) NOT NULL DEFAULT 'medium',

    CONSTRAINT "theaters_pkey" PRIMARY KEY ("theater_id")
);

-- CreateTable
CREATE TABLE "traits" (
    "trait_id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "traits_pkey" PRIMARY KEY ("trait_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "uq_battle_equipment_row" ON "battle_equipment_losses"("battle_id", "equipment_id", "side", "loss_reason");

-- CreateIndex
CREATE UNIQUE INDEX "commanders_full_name_key" ON "commanders"("full_name");

-- CreateIndex
CREATE UNIQUE INDEX "countries_country_tag_key" ON "countries"("country_tag");

-- CreateIndex
CREATE UNIQUE INDEX "countries_name_key" ON "countries"("name");

-- CreateIndex
CREATE UNIQUE INDEX "uq_template_country_name" ON "division_templates"("country_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "equipment_types_name_key" ON "equipment_types"("name");

-- CreateIndex
CREATE UNIQUE INDEX "factions_name_key" ON "factions"("name");

-- CreateIndex
CREATE UNIQUE INDEX "strategic_regions_name_key" ON "strategic_regions"("name");

-- CreateIndex
CREATE UNIQUE INDEX "uq_theater_country_name" ON "theaters"("country_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "traits_name_key" ON "traits"("name");

-- AddForeignKey
ALTER TABLE "armies" ADD CONSTRAINT "armies_commander_id_fkey" FOREIGN KEY ("commander_id") REFERENCES "commanders"("commander_id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "armies" ADD CONSTRAINT "armies_theater_id_fkey" FOREIGN KEY ("theater_id") REFERENCES "theaters"("theater_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battle_equipment_losses" ADD CONSTRAINT "battle_equipment_losses_battle_id_fkey" FOREIGN KEY ("battle_id") REFERENCES "battles"("battle_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battle_equipment_losses" ADD CONSTRAINT "battle_equipment_losses_equipment_id_fkey" FOREIGN KEY ("equipment_id") REFERENCES "equipment_types"("equipment_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battle_template_participation" ADD CONSTRAINT "battle_template_participation_battle_id_fkey" FOREIGN KEY ("battle_id") REFERENCES "battles"("battle_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battle_template_participation" ADD CONSTRAINT "battle_template_participation_template_id_fkey" FOREIGN KEY ("template_id") REFERENCES "division_templates"("template_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battles" ADD CONSTRAINT "battles_army_id_fkey" FOREIGN KEY ("army_id") REFERENCES "armies"("army_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battles" ADD CONSTRAINT "battles_enemy_country_id_fkey" FOREIGN KEY ("enemy_country_id") REFERENCES "countries"("country_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "battles" ADD CONSTRAINT "battles_province_id_fkey" FOREIGN KEY ("province_id") REFERENCES "provinces"("province_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "commander_traits" ADD CONSTRAINT "commander_traits_commander_id_fkey" FOREIGN KEY ("commander_id") REFERENCES "commanders"("commander_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "commander_traits" ADD CONSTRAINT "commander_traits_trait_id_fkey" FOREIGN KEY ("trait_id") REFERENCES "traits"("trait_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "commanders" ADD CONSTRAINT "commanders_country_id_fkey" FOREIGN KEY ("country_id") REFERENCES "countries"("country_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "countries" ADD CONSTRAINT "countries_faction_id_fkey" FOREIGN KEY ("faction_id") REFERENCES "factions"("faction_id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "division_templates" ADD CONSTRAINT "division_templates_country_id_fkey" FOREIGN KEY ("country_id") REFERENCES "countries"("country_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "provinces" ADD CONSTRAINT "provinces_region_id_fkey" FOREIGN KEY ("region_id") REFERENCES "strategic_regions"("region_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "theaters" ADD CONSTRAINT "theaters_country_id_fkey" FOREIGN KEY ("country_id") REFERENCES "countries"("country_id") ON DELETE RESTRICT ON UPDATE NO ACTION;

