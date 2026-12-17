-- CreateTable
CREATE TABLE "deal_comments" (
    "id" SERIAL NOT NULL,
    "comment" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deal_id" INTEGER NOT NULL,

    CONSTRAINT "deal_comments_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "deal_comments" ADD CONSTRAINT "deal_comments_deal_id_fkey" FOREIGN KEY ("deal_id") REFERENCES "deals"("id") ON DELETE CASCADE ON UPDATE CASCADE;
