CREATE TABLE "wishlist" (
    "id" SERIAL NOT NULL,
    "user_id" INTEGER NOT NULL,
    "game_id" INTEGER NOT NULL,

    CONSTRAINT "wishlist_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "wishlist_user_id_game_id_key"
ON "wishlist"("user_id", "game_id");

ALTER TABLE "wishlist"
ADD CONSTRAINT "wishlist_user_id_fkey"
FOREIGN KEY ("user_id") REFERENCES "users"("user_id")
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "wishlist"
ADD CONSTRAINT "wishlist_game_id_fkey"
FOREIGN KEY ("game_id") REFERENCES "games"("game_id")
ON DELETE NO ACTION ON UPDATE NO ACTION;
