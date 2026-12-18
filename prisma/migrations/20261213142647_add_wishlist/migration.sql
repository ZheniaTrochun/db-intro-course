-- CreateTable
CREATE TABLE "lab5_normalized"."wishlist" (
    "id" SERIAL NOT NULL,
    "user_id" INTEGER NOT NULL,
    "game_id" INTEGER NOT NULL,
    "added_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "wishlist_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "wishlist_user_id_game_id_key" ON "lab5_normalized"."wishlist"("user_id", "game_id");

-- AddForeignKey
ALTER TABLE "lab5_normalized"."wishlist" ADD CONSTRAINT "wishlist_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "lab5_normalized"."users"("user_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."wishlist" ADD CONSTRAINT "wishlist_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "lab5_normalized"."games"("game_id") ON DELETE RESTRICT ON UPDATE CASCADE;
