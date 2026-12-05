-- CreateTable
CREATE TABLE "trainer_review" (
    "review_id" SERIAL NOT NULL,
    "trainer_id" INTEGER NOT NULL,
    "client_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" VARCHAR(255),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "trainer_review_pkey" PRIMARY KEY ("review_id")
);

-- AddForeignKey
ALTER TABLE "trainer_review" ADD CONSTRAINT "trainer_review_trainer_id_fkey" FOREIGN KEY ("trainer_id") REFERENCES "trainer"("trainer_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "trainer_review" ADD CONSTRAINT "trainer_review_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "client"("client_id") ON DELETE RESTRICT ON UPDATE CASCADE;
