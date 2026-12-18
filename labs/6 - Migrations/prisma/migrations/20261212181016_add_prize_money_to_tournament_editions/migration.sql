/*
  Warnings:

  - You are about to drop the column `turning_pro_year` on the `players` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "players" DROP COLUMN "turning_pro_year";

-- AlterTable
ALTER TABLE "tournamenteditions" ADD COLUMN     "prize_money" INTEGER;
