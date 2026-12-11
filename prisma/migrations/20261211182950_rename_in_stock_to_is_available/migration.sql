/*
  Warnings:

  - You are about to drop the column `in_stock` on the `product` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "product" DROP COLUMN "in_stock",
ADD COLUMN     "is_available" BOOLEAN NOT NULL DEFAULT true;
