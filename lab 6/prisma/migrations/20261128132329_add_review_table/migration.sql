-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "client_id" INTEGER NOT NULL,
    "court_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "client"("client_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_court_id_fkey" FOREIGN KEY ("court_id") REFERENCES "court"("court_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
