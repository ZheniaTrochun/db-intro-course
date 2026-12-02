-- CreateTable
CREATE TABLE "property_review" (
    "review_id" SERIAL NOT NULL,
    "property_id" INTEGER NOT NULL,
    "tenant_id" INTEGER,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "property_review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE INDEX "idx_property_review_property_id" ON "property_review"("property_id");

-- CreateIndex
CREATE INDEX "idx_property_review_tenant_id" ON "property_review"("tenant_id");

-- AddForeignKey
ALTER TABLE "property_review" ADD CONSTRAINT "property_review_property_id_fkey" FOREIGN KEY ("property_id") REFERENCES "new_property"("property_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "property_review" ADD CONSTRAINT "property_review_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "new_tenant"("tenant_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
