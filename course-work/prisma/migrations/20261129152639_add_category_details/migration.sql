-- CreateTable
CREATE TABLE "category_details" (
    "category_id" INTEGER NOT NULL,
    "description" TEXT NOT NULL,

    CONSTRAINT "category_details_pkey" PRIMARY KEY ("category_id")
);

-- AddForeignKey
ALTER TABLE "category_details" ADD CONSTRAINT "fk_category_details_category" FOREIGN KEY ("category_id") REFERENCES "category"("category_id") ON DELETE CASCADE ON UPDATE NO ACTION;
