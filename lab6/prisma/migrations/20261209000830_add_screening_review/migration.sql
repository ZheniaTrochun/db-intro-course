-- CreateTable
CREATE TABLE "screening_review" (
    "review_id" SERIAL NOT NULL,
    "ticketid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "screening_review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "screening_review_ticketid_key" ON "screening_review"("ticketid");

-- AddForeignKey
ALTER TABLE "screening_review" ADD CONSTRAINT "screening_review_ticketid_fkey" FOREIGN KEY ("ticketid") REFERENCES "ticket"("ticketid") ON DELETE CASCADE ON UPDATE CASCADE;
