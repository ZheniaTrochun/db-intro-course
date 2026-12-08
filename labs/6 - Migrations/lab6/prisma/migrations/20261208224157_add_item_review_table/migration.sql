-- CreateTable
CREATE TABLE "item_review" (
    "review_id" SERIAL NOT NULL,
    "item_id" INTEGER NOT NULL,
    "player_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "item_review_pkey" PRIMARY KEY ("review_id")
);

-- AddForeignKey
ALTER TABLE "item_review" ADD CONSTRAINT "fk_review_item" FOREIGN KEY ("item_id") REFERENCES "item"("item_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "item_review" ADD CONSTRAINT "fk_review_player" FOREIGN KEY ("player_id") REFERENCES "player"("player_id") ON DELETE CASCADE ON UPDATE CASCADE;
