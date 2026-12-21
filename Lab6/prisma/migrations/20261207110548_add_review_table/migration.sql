-- CreateTable
CREATE TABLE "review" (
    "reviewid" SERIAL NOT NULL,
    "ingredientid" INTEGER NOT NULL,
    "customerid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "createdate" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("reviewid")
);

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_ingredientid_fkey" FOREIGN KEY ("ingredientid") REFERENCES "ingredient"("ingredientid") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_customerid_fkey" FOREIGN KEY ("customerid") REFERENCES "customer"("customerid") ON DELETE RESTRICT ON UPDATE CASCADE;
