/*
  Warnings:

  - Added the required column `param2` to the `new_table` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "new_table" ADD COLUMN     "param2" INTEGER NOT NULL;
