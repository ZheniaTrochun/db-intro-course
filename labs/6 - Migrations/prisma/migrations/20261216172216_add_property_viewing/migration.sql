-- CreateTable
CREATE TABLE "property_viewing" (
    "viewing_id" SERIAL NOT NULL,
    "property_id" INTEGER NOT NULL,
    "tenant_id" INTEGER NOT NULL,
    "viewing_date" DATE NOT NULL,
    "notes" VARCHAR(200),

    CONSTRAINT "property_viewing_pkey" PRIMARY KEY ("viewing_id")
);

-- AddForeignKey
ALTER TABLE "property_viewing" ADD CONSTRAINT "property_viewing_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "property"("property_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "property_viewing" ADD CONSTRAINT "property_viewing_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("tenant_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
