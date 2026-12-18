-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "back_hand_type" AS ENUM ('One-handed', 'Two-handed');

-- CreateEnum
CREATE TYPE "career_status_type" AS ENUM ('Active', 'Retired');

-- CreateEnum
CREATE TYPE "court_surface" AS ENUM ('Hard', 'Clay', 'Grass', 'Carpet');

-- CreateEnum
CREATE TYPE "match_round" AS ENUM ('R128', 'R64', 'R32', 'R16', 'Quarterfinal', 'Semifinal', 'Final');

-- CreateEnum
CREATE TYPE "match_status" AS ENUM ('Scheduled', 'Live', 'Finished', 'Retired', 'Walkover');

-- CreateEnum
CREATE TYPE "plays_hand_type" AS ENUM ('Right', 'Left', 'Ambidextrous');

-- CreateEnum
CREATE TYPE "tournament_category" AS ENUM ('Grand Slam', 'WTA 1000', 'WTA 500', 'WTA 250', 'WTA Finals');

-- CreateTable
CREATE TABLE "coaches" (
    "coach_id" UUID NOT NULL,
    "player_id" UUID,
    "first_name" VARCHAR(100) NOT NULL,
    "last_name" VARCHAR(100) NOT NULL,
    "country_code" CHAR(3) NOT NULL,

    CONSTRAINT "coaches_pkey" PRIMARY KEY ("coach_id")
);

-- CreateTable
CREATE TABLE "courts" (
    "court_id" UUID NOT NULL,
    "court_name" VARCHAR(100) NOT NULL,
    "tournament_id" UUID NOT NULL,

    CONSTRAINT "courts_pkey" PRIMARY KEY ("court_id")
);

-- CreateTable
CREATE TABLE "matches" (
    "match_id" UUID NOT NULL,
    "player1_id" UUID NOT NULL,
    "player2_id" UUID NOT NULL,
    "winner_id" UUID,
    "round" "match_round" NOT NULL,
    "status" "match_status" NOT NULL DEFAULT 'Scheduled',
    "match_date" TIMESTAMPTZ(6),
    "duration_minutes" INTEGER,
    "court_id" UUID,
    "edition_id" UUID NOT NULL,

    CONSTRAINT "matches_pkey" PRIMARY KEY ("match_id")
);

-- CreateTable
CREATE TABLE "matchsets" (
    "set_id" UUID NOT NULL,
    "match_id" UUID NOT NULL,
    "set_number" INTEGER NOT NULL,
    "player1_games" INTEGER NOT NULL,
    "player2_games" INTEGER NOT NULL,
    "player1_tiebreak" INTEGER,
    "player2_tiebreak" INTEGER,

    CONSTRAINT "matchsets_pkey" PRIMARY KEY ("set_id")
);

-- CreateTable
CREATE TABLE "playermatchstatistics" (
    "stat_id" UUID NOT NULL,
    "match_id" UUID NOT NULL,
    "player_id" UUID NOT NULL,
    "aces" INTEGER DEFAULT 0,
    "double_faults" INTEGER DEFAULT 0,
    "first_serves_in" INTEGER DEFAULT 0,
    "first_serve_points_won" INTEGER DEFAULT 0,
    "first_serves_total" INTEGER DEFAULT 0,
    "second_serve_points_won" INTEGER DEFAULT 0,
    "second_serve_points_total" INTEGER DEFAULT 0,
    "break_points_converted" INTEGER DEFAULT 0,
    "break_points_saved" INTEGER DEFAULT 0,
    "break_points_opportunities" INTEGER DEFAULT 0,
    "break_points_faced" INTEGER DEFAULT 0,
    "total_points_won" INTEGER DEFAULT 0,

    CONSTRAINT "playermatchstatistics_pkey" PRIMARY KEY ("stat_id")
);

-- CreateTable
CREATE TABLE "playerrankinghistory" (
    "ranking_id" UUID NOT NULL,
    "player_id" UUID NOT NULL,
    "rank" INTEGER NOT NULL,
    "points" INTEGER NOT NULL,
    "ranking_date" DATE NOT NULL,

    CONSTRAINT "playerrankinghistory_pkey" PRIMARY KEY ("ranking_id")
);

-- CreateTable
CREATE TABLE "players" (
    "player_id" UUID NOT NULL,
    "first_name" VARCHAR(100) NOT NULL,
    "last_name" VARCHAR(100) NOT NULL,
    "country_code" CHAR(3) NOT NULL,
    "date_of_birth" DATE NOT NULL,
    "birth_place" VARCHAR(100) NOT NULL,
    "height_cm" INTEGER,
    "plays_hand" "plays_hand_type" NOT NULL,
    "back_hand" "back_hand_type" NOT NULL,
    "photo_url" TEXT,
    "turning_pro_year" INTEGER,
    "career_status" "career_status_type" NOT NULL,

    CONSTRAINT "players_pkey" PRIMARY KEY ("player_id")
);

-- CreateTable
CREATE TABLE "playertitles" (
    "title_id" UUID NOT NULL,
    "player_id" UUID NOT NULL,
    "edition_id" UUID NOT NULL,

    CONSTRAINT "playertitles_pkey" PRIMARY KEY ("title_id")
);

-- CreateTable
CREATE TABLE "tournamenteditions" (
    "edition_id" UUID NOT NULL,
    "tournament_id" UUID NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "year" INTEGER NOT NULL,

    CONSTRAINT "tournamenteditions_pkey" PRIMARY KEY ("edition_id")
);

-- CreateTable
CREATE TABLE "tournaments" (
    "tournament_id" UUID NOT NULL,
    "tournament_name" VARCHAR(150) NOT NULL,
    "category" "tournament_category" NOT NULL,
    "surface" "court_surface" NOT NULL,
    "country_code" CHAR(3) NOT NULL,
    "city" VARCHAR(100) NOT NULL,

    CONSTRAINT "tournaments_pkey" PRIMARY KEY ("tournament_id")
);

-- CreateTable
CREATE TABLE "users" (
    "user_id" UUID NOT NULL,
    "username" VARCHAR(100) NOT NULL,
    "email" VARCHAR(150) NOT NULL,
    "password_hash" VARCHAR(255) NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("user_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "unique_match_set" ON "matchsets"("match_id", "set_number");

-- CreateIndex
CREATE UNIQUE INDEX "unique_player_match_stat" ON "playermatchstatistics"("match_id", "player_id");

-- CreateIndex
CREATE UNIQUE INDEX "unique_player_data_rank" ON "playerrankinghistory"("player_id", "ranking_date");

-- CreateIndex
CREATE UNIQUE INDEX "unique_edition_champion" ON "playertitles"("edition_id");

-- CreateIndex
CREATE UNIQUE INDEX "unique_player_edition_title" ON "playertitles"("player_id", "edition_id");

-- CreateIndex
CREATE UNIQUE INDEX "unique_tournament_year" ON "tournamenteditions"("tournament_id", "year");

-- CreateIndex
CREATE UNIQUE INDEX "tournaments_name_unique" ON "tournaments"("tournament_name");

-- CreateIndex
CREATE UNIQUE INDEX "users_username_key" ON "users"("username");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- AddForeignKey
ALTER TABLE "coaches" ADD CONSTRAINT "coaches_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "players"("player_id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "courts" ADD CONSTRAINT "courts_tournament_id_fkey" FOREIGN KEY ("tournament_id") REFERENCES "tournaments"("tournament_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "matches" ADD CONSTRAINT "matches_court_id_fkey" FOREIGN KEY ("court_id") REFERENCES "courts"("court_id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "matches" ADD CONSTRAINT "matches_edition_id_fkey" FOREIGN KEY ("edition_id") REFERENCES "tournamenteditions"("edition_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "matches" ADD CONSTRAINT "matches_player1_id_fkey" FOREIGN KEY ("player1_id") REFERENCES "players"("player_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "matches" ADD CONSTRAINT "matches_player2_id_fkey" FOREIGN KEY ("player2_id") REFERENCES "players"("player_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "matches" ADD CONSTRAINT "matches_winner_id_fkey" FOREIGN KEY ("winner_id") REFERENCES "players"("player_id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "matchsets" ADD CONSTRAINT "matchsets_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "matches"("match_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "playermatchstatistics" ADD CONSTRAINT "playermatchstatistics_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "matches"("match_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "playermatchstatistics" ADD CONSTRAINT "playermatchstatistics_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "players"("player_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "playerrankinghistory" ADD CONSTRAINT "playerrankinghistory_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "players"("player_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "playertitles" ADD CONSTRAINT "playertitles_edition_id_fkey" FOREIGN KEY ("edition_id") REFERENCES "tournamenteditions"("edition_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "playertitles" ADD CONSTRAINT "playertitles_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "players"("player_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournamenteditions" ADD CONSTRAINT "tournamenteditions_tournament_id_fkey" FOREIGN KEY ("tournament_id") REFERENCES "tournaments"("tournament_id") ON DELETE CASCADE ON UPDATE NO ACTION;

