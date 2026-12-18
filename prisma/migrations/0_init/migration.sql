-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "lab5_normalized";

-- CreateTable
CREATE TABLE "lab5_normalized"."achievements" (
    "achievement_id" SERIAL NOT NULL,
    "game_id" INTEGER NOT NULL,
    "name" VARCHAR NOT NULL,
    "description" TEXT,

    CONSTRAINT "achievements_pkey" PRIMARY KEY ("achievement_id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."game_genres" (
    "id" SERIAL NOT NULL,
    "game_id" INTEGER NOT NULL,
    "genre_id" INTEGER NOT NULL,

    CONSTRAINT "game_genres_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."games" (
    "game_id" SERIAL NOT NULL,
    "title" VARCHAR NOT NULL,
    "description" TEXT,
    "release_date" DATE,
    "price" DECIMAL NOT NULL,
    "developer" VARCHAR,
    "publisher" VARCHAR,
    "cover_url" TEXT,

    CONSTRAINT "games_pkey" PRIMARY KEY ("game_id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."genres" (
    "genre_id" SERIAL NOT NULL,
    "name" VARCHAR NOT NULL,
    "description" TEXT,

    CONSTRAINT "genres_pkey" PRIMARY KEY ("genre_id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."libraries" (
    "library_id" SERIAL NOT NULL,
    "user_id" INTEGER NOT NULL,

    CONSTRAINT "libraries_pkey" PRIMARY KEY ("library_id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."library_games" (
    "id" SERIAL NOT NULL,
    "library_id" INTEGER NOT NULL,
    "game_id" INTEGER NOT NULL,
    "added_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "library_games_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."purchases" (
    "purchase_id" SERIAL NOT NULL,
    "user_id" INTEGER NOT NULL,
    "game_id" INTEGER NOT NULL,
    "purchase_date" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "price" DECIMAL NOT NULL,
    "payment_method" VARCHAR NOT NULL,

    CONSTRAINT "purchases_pkey" PRIMARY KEY ("purchase_id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."reviews" (
    "review_id" SERIAL NOT NULL,
    "user_id" INTEGER NOT NULL,
    "game_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reviews_pkey" PRIMARY KEY ("review_id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."user_achievements" (
    "id" SERIAL NOT NULL,
    "achievement_id" INTEGER NOT NULL,
    "user_id" INTEGER NOT NULL,
    "unlocked_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_achievements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lab5_normalized"."users" (
    "user_id" SERIAL NOT NULL,
    "nickname" VARCHAR NOT NULL,
    "name" VARCHAR NOT NULL,
    "email" VARCHAR NOT NULL,
    "avatar" VARCHAR,
    "login" VARCHAR NOT NULL,
    "password" VARCHAR NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("user_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "achievements_game_id_name_key" ON "lab5_normalized"."achievements"("game_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "game_genres_game_id_genre_id_key" ON "lab5_normalized"."game_genres"("game_id", "genre_id");

-- CreateIndex
CREATE UNIQUE INDEX "games_title_key" ON "lab5_normalized"."games"("title");

-- CreateIndex
CREATE UNIQUE INDEX "genres_name_key" ON "lab5_normalized"."genres"("name");

-- CreateIndex
CREATE UNIQUE INDEX "libraries_user_id_key" ON "lab5_normalized"."libraries"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "library_games_library_id_game_id_key" ON "lab5_normalized"."library_games"("library_id", "game_id");

-- CreateIndex
CREATE UNIQUE INDEX "reviews_user_id_game_id_key" ON "lab5_normalized"."reviews"("user_id", "game_id");

-- CreateIndex
CREATE UNIQUE INDEX "user_achievements_achievement_id_user_id_key" ON "lab5_normalized"."user_achievements"("achievement_id", "user_id");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "lab5_normalized"."users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "users_login_key" ON "lab5_normalized"."users"("login");

-- AddForeignKey
ALTER TABLE "lab5_normalized"."achievements" ADD CONSTRAINT "achievements_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "lab5_normalized"."games"("game_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."game_genres" ADD CONSTRAINT "game_genres_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "lab5_normalized"."games"("game_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."game_genres" ADD CONSTRAINT "game_genres_genre_id_fkey" FOREIGN KEY ("genre_id") REFERENCES "lab5_normalized"."genres"("genre_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."libraries" ADD CONSTRAINT "libraries_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "lab5_normalized"."users"("user_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."library_games" ADD CONSTRAINT "library_games_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "lab5_normalized"."games"("game_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."library_games" ADD CONSTRAINT "library_games_library_id_fkey" FOREIGN KEY ("library_id") REFERENCES "lab5_normalized"."libraries"("library_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."purchases" ADD CONSTRAINT "purchases_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "lab5_normalized"."games"("game_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."purchases" ADD CONSTRAINT "purchases_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "lab5_normalized"."users"("user_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."reviews" ADD CONSTRAINT "reviews_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "lab5_normalized"."games"("game_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."reviews" ADD CONSTRAINT "reviews_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "lab5_normalized"."users"("user_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."user_achievements" ADD CONSTRAINT "user_achievements_achievement_id_fkey" FOREIGN KEY ("achievement_id") REFERENCES "lab5_normalized"."achievements"("achievement_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "lab5_normalized"."user_achievements" ADD CONSTRAINT "user_achievements_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "lab5_normalized"."users"("user_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

