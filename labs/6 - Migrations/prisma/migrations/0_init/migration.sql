-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "application" (
    "application_id" SERIAL NOT NULL,
    "tenant_id" INTEGER NOT NULL,
    "property_id" INTEGER NOT NULL,
    "submission_date" DATE NOT NULL,
    "status" VARCHAR(20) NOT NULL,

    CONSTRAINT "application_pkey" PRIMARY KEY ("application_id")
);

-- CreateTable
CREATE TABLE "lease_agreement" (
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
CREATE TABLE "property" (
    "property_id" SERIAL NOT NULL,
    "owner_id" INTEGER NOT NULL,
    "city" VARCHAR(50) NOT NULL,
    "street" VARCHAR(80) NOT NULL,
    "building_number" VARCHAR(15) NOT NULL,
    "apartment_number" VARCHAR(15),

    CONSTRAINT "property_pkey" PRIMARY KEY ("property_id")
);

-- CreateTable
CREATE TABLE "property_owner" (
    "owner_id" SERIAL NOT NULL,
    "last_name" VARCHAR(40) NOT NULL,
    "first_name" VARCHAR(40) NOT NULL,
    "middle_name" VARCHAR(40),
    "phone_number" VARCHAR(20) NOT NULL,
    "passport_data" VARCHAR(20) NOT NULL,

    CONSTRAINT "property_owner_pkey" PRIMARY KEY ("owner_id")
);

-- CreateTable
CREATE TABLE "realtor" (
    "realtor_id" SERIAL NOT NULL,
    "last_name" VARCHAR(40) NOT NULL,
    "first_name" VARCHAR(40) NOT NULL,
    "middle_name" VARCHAR(40),
    "phone_number" VARCHAR(20) NOT NULL,
    "commission_rate" DECIMAL(5,2) NOT NULL,

    CONSTRAINT "realtor_pkey" PRIMARY KEY ("realtor_id")
);

-- CreateTable
CREATE TABLE "tenant" (
    "tenant_id" SERIAL NOT NULL,
    "last_name" VARCHAR(40) NOT NULL,
    "first_name" VARCHAR(40) NOT NULL,
    "middle_name" VARCHAR(40),
    "phone_number" VARCHAR(20) NOT NULL,

    CONSTRAINT "tenant_pkey" PRIMARY KEY ("tenant_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "property_owner_phone_number_key" ON "property_owner"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "property_owner_passport_data_key" ON "property_owner"("passport_data");

-- CreateIndex
CREATE UNIQUE INDEX "realtor_phone_number_key" ON "realtor"("phone_number");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_phone_number_key" ON "tenant"("phone_number");

-- AddForeignKey
ALTER TABLE "application" ADD CONSTRAINT "application_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "property"("property_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "application" ADD CONSTRAINT "application_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("tenant_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lease_agreement" ADD CONSTRAINT "lease_agreement_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "property"("property_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lease_agreement" ADD CONSTRAINT "lease_agreement_realtor_id_fkey" FOREIGN KEY ("realtor_id") REFERENCES "realtor"("realtor_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lease_agreement" ADD CONSTRAINT "lease_agreement_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("tenant_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "property" ADD CONSTRAINT "property_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "property_owner"("owner_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
