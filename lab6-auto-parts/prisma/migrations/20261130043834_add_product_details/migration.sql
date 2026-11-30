-- CreateTable
CREATE TABLE "product_details" (
    "product_id" INTEGER NOT NULL,
    "description" TEXT,

    CONSTRAINT "product_details_pkey" PRIMARY KEY ("product_id")
);

-- AddForeignKey
ALTER TABLE "product_details" ADD CONSTRAINT "product_details_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("product_id") ON DELETE CASCADE ON UPDATE NO ACTION;
