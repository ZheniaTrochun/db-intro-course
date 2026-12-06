-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "copy_condition" AS ENUM ('good', 'normal', 'bad', 'lost');

-- CreateEnum
CREATE TYPE "creator_role" AS ENUM ('author', 'translator', 'compiler', 'illustrator');

-- CreateEnum
CREATE TYPE "fine_status" AS ENUM ('unpaid', 'paid', 'waived');

-- CreateEnum
CREATE TYPE "fine_type" AS ENUM ('overdue', 'damage', 'loss', 'violation');

-- CreateEnum
CREATE TYPE "reader_status" AS ENUM ('active', 'blocked');

-- CreateTable
CREATE TABLE "adm_fine" (
    "adm_fine_id" SERIAL NOT NULL,
    "reader_id" INTEGER NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "start_date" DATE NOT NULL DEFAULT CURRENT_DATE,
    "closed_date" DATE,
    "fine_type" "fine_type" NOT NULL,
    "fine_status" "fine_status" NOT NULL DEFAULT 'unpaid',
    "description" VARCHAR(256) NOT NULL,

    CONSTRAINT "adm_fine_pkey" PRIMARY KEY ("adm_fine_id")
);

-- CreateTable
CREATE TABLE "copy" (
    "copy_id" SERIAL NOT NULL,
    "issue_id" INTEGER NOT NULL,
    "barcode" VARCHAR(32) NOT NULL,
    "copy_condition" "copy_condition" NOT NULL DEFAULT 'good',
    "reg_date" DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT "copy_pkey" PRIMARY KEY ("copy_id")
);

-- CreateTable
CREATE TABLE "creator" (
    "creator_id" SERIAL NOT NULL,
    "first_name" VARCHAR(64) NOT NULL,
    "last_name" VARCHAR(64),
    "middle_name" VARCHAR(32),
    "pseudonym" VARCHAR(64),

    CONSTRAINT "creator_pkey" PRIMARY KEY ("creator_id")
);

-- CreateTable
CREATE TABLE "genre" (
    "genre_id" SERIAL NOT NULL,
    "genre_name" VARCHAR(64) NOT NULL,
    "short_description" VARCHAR(2056),
    "additional_description" JSONB,

    CONSTRAINT "genre_pkey" PRIMARY KEY ("genre_id")
);

-- CreateTable
CREATE TABLE "issue" (
    "issue_id" SERIAL NOT NULL,
    "isbn" VARCHAR(32),
    "title" VARCHAR(256) NOT NULL,
    "publication_year" SMALLINT,
    "pages" INTEGER NOT NULL,

    CONSTRAINT "issue_pkey" PRIMARY KEY ("issue_id")
);

-- CreateTable
CREATE TABLE "issue_creator" (
    "issue_id" INTEGER NOT NULL,
    "creator_id" INTEGER NOT NULL,
    "creator_role" "creator_role" NOT NULL,

    CONSTRAINT "issue_creator_pkey" PRIMARY KEY ("issue_id","creator_id","creator_role")
);

-- CreateTable
CREATE TABLE "issue_genre" (
    "issue_id" INTEGER NOT NULL,
    "genre_id" INTEGER NOT NULL,

    CONSTRAINT "issue_genre_pkey" PRIMARY KEY ("issue_id","genre_id")
);

-- CreateTable
CREATE TABLE "issue_language" (
    "issue_id" INTEGER NOT NULL,
    "language_id" INTEGER NOT NULL,

    CONSTRAINT "issue_language_pkey" PRIMARY KEY ("issue_id","language_id")
);

-- CreateTable
CREATE TABLE "language" (
    "language_id" SERIAL NOT NULL,
    "language_name" VARCHAR(64) NOT NULL,

    CONSTRAINT "language_pkey" PRIMARY KEY ("language_id")
);

-- CreateTable
CREATE TABLE "loan" (
    "loan_id" SERIAL NOT NULL,
    "reader_id" INTEGER NOT NULL,
    "copy_id" INTEGER NOT NULL,
    "start_date" DATE NOT NULL DEFAULT CURRENT_DATE,
    "end_date" DATE NOT NULL,
    "closed_date" DATE,
    "final_condition" "copy_condition",

    CONSTRAINT "loan_pkey" PRIMARY KEY ("loan_id")
);

-- CreateTable
CREATE TABLE "loan_fine" (
    "loan_fine_id" SERIAL NOT NULL,
    "loan_id" INTEGER NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "start_date" DATE NOT NULL DEFAULT CURRENT_DATE,
    "closed_date" DATE,
    "fine_type" "fine_type" NOT NULL,
    "fine_status" "fine_status" NOT NULL DEFAULT 'unpaid',
    "description" VARCHAR(256) NOT NULL,

    CONSTRAINT "loan_fine_pkey" PRIMARY KEY ("loan_fine_id")
);

-- CreateTable
CREATE TABLE "reader" (
    "reader_id" SERIAL NOT NULL,
    "tel_no" VARCHAR(32) NOT NULL,
    "first_name" VARCHAR(32) NOT NULL,
    "last_name" VARCHAR(32) NOT NULL,
    "middle_name" VARCHAR(32),
    "reader_status" "reader_status" NOT NULL DEFAULT 'active',
    "reg_date" DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT "reader_pkey" PRIMARY KEY ("reader_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "copy_barcode_key" ON "copy"("barcode");

-- CreateIndex
CREATE UNIQUE INDEX "genre_genre_name_key" ON "genre"("genre_name");

-- CreateIndex
CREATE UNIQUE INDEX "issue_isbn_key" ON "issue"("isbn");

-- CreateIndex
CREATE UNIQUE INDEX "language_language_name_key" ON "language"("language_name");

-- CreateIndex
CREATE UNIQUE INDEX "reader_tel_no_key" ON "reader"("tel_no");

-- AddForeignKey
ALTER TABLE "adm_fine" ADD CONSTRAINT "adm_fine_reader_id_fkey" FOREIGN KEY ("reader_id") REFERENCES "reader"("reader_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "copy" ADD CONSTRAINT "copy_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES "issue"("issue_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "issue_creator" ADD CONSTRAINT "issue_creator_creator_id_fkey" FOREIGN KEY ("creator_id") REFERENCES "creator"("creator_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "issue_creator" ADD CONSTRAINT "issue_creator_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES "issue"("issue_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "issue_genre" ADD CONSTRAINT "issue_genre_genre_id_fkey" FOREIGN KEY ("genre_id") REFERENCES "genre"("genre_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "issue_genre" ADD CONSTRAINT "issue_genre_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES "issue"("issue_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "issue_language" ADD CONSTRAINT "issue_language_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES "issue"("issue_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "issue_language" ADD CONSTRAINT "issue_language_language_id_fkey" FOREIGN KEY ("language_id") REFERENCES "language"("language_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "loan" ADD CONSTRAINT "loan_copy_id_fkey" FOREIGN KEY ("copy_id") REFERENCES "copy"("copy_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "loan" ADD CONSTRAINT "loan_reader_id_fkey" FOREIGN KEY ("reader_id") REFERENCES "reader"("reader_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "loan_fine" ADD CONSTRAINT "loan_fine_loan_id_fkey" FOREIGN KEY ("loan_id") REFERENCES "loan"("loan_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
