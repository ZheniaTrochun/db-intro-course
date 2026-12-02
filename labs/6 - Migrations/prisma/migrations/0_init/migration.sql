-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "application_status" (
    "status_id" SERIAL NOT NULL,
    "status_name" VARCHAR(20) NOT NULL,

    CONSTRAINT "application_status_pkey" PRIMARY KEY ("status_id")
);

-- CreateTable
CREATE TABLE "city" (
    "city_id" SERIAL NOT NULL,
    "city_name" VARCHAR(50) NOT NULL,

    CONSTRAINT "city_pkey" PRIMARY KEY ("city_id")
);

-- CreateTable
CREATE TABLE "new_application" (
    "application_id" SERIAL NOT NULL,
    "tenant_id" INTEGER NOT NULL,
    "property_id" INTEGER NOT NULL,
    "submission_date" DATE NOT NULL,
    "status_id" INTEGER NOT NULL,

    CONSTRAINT "application_pkey" PRIMARY KEY ("application_id")
);

-- CreateTable
CREATE TABLE "new_lease_agreement" (
    "lease_id" SERIAL NOT NULL,
    "property_id" INTEGER NOT NULL,
    "tenant_id" INTEGER NOT NULL,
    "realtor_id" INTEGER,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "rental_amount" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "lease_agreement_pkey" PRIMARY KEY ("lease_id")
);

-- CreateTable
CREATE TABLE "new_property" (
    "property_id" SERIAL NOT NULL,
    "owner_id" INTEGER NOT NULL,
    "city_id" INTEGER NOT NULL,
    "street" VARCHAR(80) NOT NULL,
    "building_number" VARCHAR(15) NOT NULL,
    "apartment_number" VARCHAR(15),

    CONSTRAINT "property_pkey" PRIMARY KEY ("property_id")
);

-- CreateTable
CREATE TABLE "new_property_owner" (
    "owner_id" SERIAL NOT NULL,
    "phone_number" VARCHAR(20) NOT NULL,
    "passport_data" VARCHAR(20) NOT NULL,
    "last_name" VARCHAR(40) NOT NULL,
    "first_name" VARCHAR(40) NOT NULL,
    "middle_name" VARCHAR(40) NOT NULL,

    CONSTRAINT "property_owner_pkey" PRIMARY KEY ("owner_id")
);

-- CreateTable
CREATE TABLE "new_realtor" (
    "realtor_id" SERIAL NOT NULL,
    "phone_number" VARCHAR(20) NOT NULL,
    "commission_rate" DECIMAL(4,2) NOT NULL,
    "last_name" VARCHAR(40) NOT NULL,
    "first_name" VARCHAR(40) NOT NULL,
    "middle_name" VARCHAR(40) NOT NULL,

    CONSTRAINT "realtor_pkey" PRIMARY KEY ("realtor_id")
);

-- CreateTable
CREATE TABLE "new_tenant" (
    "tenant_id" SERIAL NOT NULL,
    "phone_number" VARCHAR(20) NOT NULL,
    "last_name" VARCHAR(40) NOT NULL,
    "first_name" VARCHAR(40) NOT NULL,
    "middle_name" VARCHAR(40) NOT NULL,

    CONSTRAINT "tenant_pkey" PRIMARY KEY ("tenant_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "application_status_status_name_key" ON "application_status"("status_name");

-- CreateIndex
CREATE UNIQUE INDEX "city_city_name_key" ON "city"("city_name");

-- CreateIndex
CREATE UNIQUE INDEX "uq_property_address" ON "new_property"("city_id", "street", "building_number", "apartment_number");

-- CreateIndex
CREATE UNIQUE INDEX "property_owner_phone_number_key" ON "new_property_owner"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "property_owner_passport_data_key" ON "new_property_owner"("passport_data");

-- CreateIndex
CREATE UNIQUE INDEX "uq_property_owner_fio" ON "new_property_owner"("last_name", "first_name", "middle_name");

-- CreateIndex
CREATE UNIQUE INDEX "realtor_phone_number_key" ON "new_realtor"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "uq_realtor_fio" ON "new_realtor"("last_name", "first_name", "middle_name");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_phone_number_key" ON "new_tenant"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "uq_tenant_fio" ON "new_tenant"("last_name", "first_name", "middle_name");

-- AddForeignKey
ALTER TABLE "new_application" ADD CONSTRAINT "application_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "new_property"("property_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_application" ADD CONSTRAINT "application_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "new_tenant"("tenant_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_application" ADD CONSTRAINT "fk_application_status" FOREIGN KEY ("status_id") REFERENCES "application_status"("status_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_lease_agreement" ADD CONSTRAINT "lease_agreement_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "new_property"("property_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_lease_agreement" ADD CONSTRAINT "lease_agreement_realtor_id_fkey" FOREIGN KEY ("realtor_id") REFERENCES "new_realtor"("realtor_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_lease_agreement" ADD CONSTRAINT "lease_agreement_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "new_tenant"("tenant_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_property" ADD CONSTRAINT "fk_property_city" FOREIGN KEY ("city_id") REFERENCES "city"("city_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "new_property" ADD CONSTRAINT "property_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "new_property_owner"("owner_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

