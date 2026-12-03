-- CreateEnum
CREATE TYPE "encounter_status" AS ENUM ('ongoing', 'scheduled', 'finished');

-- CreateEnum
CREATE TYPE "team_member_status" AS ENUM ('active', 'left', 'kicked');

-- CreateEnum
CREATE TYPE "team_role" AS ENUM ('player', 'captain');

-- CreateEnum
CREATE TYPE "team_status" AS ENUM ('active', 'disbanded', 'deleted');

-- CreateEnum
CREATE TYPE "tournament_participant_status" AS ENUM ('pending', 'accepted', 'rejected', 'deleted');

-- CreateEnum
CREATE TYPE "tournament_status" AS ENUM ('registration', 'ongoing', 'finished', 'deleted');

-- CreateEnum
CREATE TYPE "user_status" AS ENUM ('active', 'deleted', 'banned');

-- CreateTable
CREATE TABLE "encounter" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "tournament_id" UUID NOT NULL,
    "stage" VARCHAR(15) NOT NULL,
    "next_encounter_id" UUID,
    "max_matches" SMALLINT NOT NULL,
    "status" "encounter_status" NOT NULL DEFAULT 'scheduled',

    CONSTRAINT "encounter_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "encounter_participant" (
    "encounter_id" UUID NOT NULL,
    "tournament_application_id" UUID NOT NULL,
    "is_winner" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "encounter_participant_pkey" PRIMARY KEY ("encounter_id","tournament_application_id")
);

-- CreateTable
CREATE TABLE "game" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "game_name" VARCHAR(30) NOT NULL,
    "logo_url" TEXT,

    CONSTRAINT "game_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "game_account" (
    "user_id" UUID NOT NULL,
    "game_id" UUID NOT NULL,
    "game_account_id" TEXT NOT NULL,

    CONSTRAINT "game_account_pkey" PRIMARY KEY ("user_id","game_id")
);

-- CreateTable
CREATE TABLE "match" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "match_game_id" TEXT NOT NULL,
    "encounter_id" UUID NOT NULL,
    "map_order" SMALLINT NOT NULL,
    "winner_tournament_application_id" UUID,

    CONSTRAINT "match_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "player_statistic" (
    "match_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "kills" SMALLINT,
    "deaths" SMALLINT,
    "assists" SMALLINT,

    CONSTRAINT "player_statistic_pkey" PRIMARY KEY ("match_id","user_id")
);

-- CreateTable
CREATE TABLE "team" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(20) NOT NULL,
    "avatar_url" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "max_team_players" SMALLINT,
    "status" "team_status" NOT NULL DEFAULT 'active',

    CONSTRAINT "team_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "team_member" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "team_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "joined_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "leave_at" TIMESTAMP(6),
    "status" "team_member_status" NOT NULL DEFAULT 'active',

    CONSTRAINT "team_member_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "team_member_role" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "team_member_id" UUID NOT NULL,
    "role" "team_role" NOT NULL,

    CONSTRAINT "team_member_role_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tournament" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "game_id" UUID NOT NULL,
    "organizer_id" UUID NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "start_at" TIMESTAMP(6),
    "name" VARCHAR(30) NOT NULL,
    "prize_pool" DECIMAL(10,2),
    "currency" VARCHAR(15),
    "max_teams" SMALLINT,
    "min_teams" SMALLINT,
    "min_team_players" SMALLINT NOT NULL,
    "max_team_players" SMALLINT,
    "status" "tournament_status" NOT NULL DEFAULT 'registration',

    CONSTRAINT "tournament_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tournament_application" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "tournament_id" UUID NOT NULL,
    "team_id" UUID NOT NULL,
    "status" "tournament_participant_status" NOT NULL DEFAULT 'pending',

    CONSTRAINT "tournament_application_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tournament_application_member" (
    "tournament_application_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,

    CONSTRAINT "tournament_application_member_pkey" PRIMARY KEY ("tournament_application_id","user_id")
);

-- CreateTable
CREATE TABLE "user" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "email" VARCHAR(100) NOT NULL,
    "hashed_password" TEXT NOT NULL,
    "nickname" VARCHAR(20) NOT NULL,
    "name" VARCHAR(20),
    "description" TEXT,
    "avatar_url" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" "user_status" NOT NULL DEFAULT 'active',

    CONSTRAINT "user_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "game_game_name_key" ON "game"("game_name");

-- CreateIndex
CREATE UNIQUE INDEX "game_account_game_account_id_key" ON "game_account"("game_account_id");

-- CreateIndex
CREATE UNIQUE INDEX "match_encounter_id_map_order_key" ON "match"("encounter_id", "map_order");

-- CreateIndex
CREATE UNIQUE INDEX "team_name_key" ON "team"("name");

-- CreateIndex
CREATE UNIQUE INDEX "tournament_application_tournament_id_team_id_key" ON "tournament_application"("tournament_id", "team_id");

-- CreateIndex
CREATE UNIQUE INDEX "user_email_key" ON "user"("email");

-- CreateIndex
CREATE UNIQUE INDEX "user_nickname_key" ON "user"("nickname");

-- AddForeignKey
ALTER TABLE "encounter" ADD CONSTRAINT "encounter_next_encounter_id_fkey" FOREIGN KEY ("next_encounter_id") REFERENCES "encounter"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "encounter" ADD CONSTRAINT "encounter_tournament_id_fkey" FOREIGN KEY ("tournament_id") REFERENCES "tournament"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "encounter_participant" ADD CONSTRAINT "encounter_participant_encounter_id_fkey" FOREIGN KEY ("encounter_id") REFERENCES "encounter"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "encounter_participant" ADD CONSTRAINT "encounter_participant_tournament_application_id_fkey" FOREIGN KEY ("tournament_application_id") REFERENCES "tournament_application"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "game_account" ADD CONSTRAINT "game_account_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "game"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "game_account" ADD CONSTRAINT "game_account_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "match" ADD CONSTRAINT "match_encounter_id_fkey" FOREIGN KEY ("encounter_id") REFERENCES "encounter"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "match" ADD CONSTRAINT "match_winner_tournament_application_id_fkey" FOREIGN KEY ("winner_tournament_application_id") REFERENCES "tournament_application"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "player_statistic" ADD CONSTRAINT "player_statistic_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "match"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "player_statistic" ADD CONSTRAINT "player_statistic_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "team_member" ADD CONSTRAINT "team_member_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "team"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "team_member" ADD CONSTRAINT "team_member_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "team_member_role" ADD CONSTRAINT "team_member_role_team_member_id_fkey" FOREIGN KEY ("team_member_id") REFERENCES "team_member"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournament" ADD CONSTRAINT "tournament_game_id_fkey" FOREIGN KEY ("game_id") REFERENCES "game"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournament" ADD CONSTRAINT "tournament_organizer_id_fkey" FOREIGN KEY ("organizer_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournament_application" ADD CONSTRAINT "tournament_application_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "team"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournament_application" ADD CONSTRAINT "tournament_application_tournament_id_fkey" FOREIGN KEY ("tournament_id") REFERENCES "tournament"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournament_application_member" ADD CONSTRAINT "tournament_application_member_tournament_application_id_fkey" FOREIGN KEY ("tournament_application_id") REFERENCES "tournament_application"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tournament_application_member" ADD CONSTRAINT "tournament_application_member_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
