-- CreateEnum
CREATE TYPE "copy_status" AS ENUM ('available', 'borrowed', 'discarded');

-- CreateEnum
CREATE TYPE "reader_status" AS ENUM ('active', 'blocked');

-- CreateTable
CREATE TABLE "author" (
    "author_id" SERIAL NOT NULL,
    "author_first_name" TEXT NOT NULL,
    "author_last_name" TEXT NOT NULL,
    "country" TEXT,

    CONSTRAINT "author_pkey" PRIMARY KEY ("author_id")
);

-- CreateTable
CREATE TABLE "book" (
    "book_id" SERIAL NOT NULL,
    "title" TEXT NOT NULL,
    "isbn" TEXT NOT NULL,
    "year_of_publication" INTEGER,

    CONSTRAINT "book_pkey" PRIMARY KEY ("book_id")
);

-- CreateTable
CREATE TABLE "book_author" (
    "book_id" INTEGER NOT NULL,
    "author_id" INTEGER NOT NULL,

    CONSTRAINT "book_author_pkey" PRIMARY KEY ("book_id","author_id")
);

-- CreateTable
CREATE TABLE "borrowing" (
    "borrowing_id" SERIAL NOT NULL,
    "copy_id" INTEGER NOT NULL,
    "reader_id" INTEGER NOT NULL,
    "borrow_date" DATE NOT NULL DEFAULT CURRENT_DATE,
    "due_date" DATE NOT NULL,
    "return_date" DATE,

    CONSTRAINT "borrowing_pkey" PRIMARY KEY ("borrowing_id")
);

-- CreateTable
CREATE TABLE "copy" (
    "copy_id" SERIAL NOT NULL,
    "book_id" INTEGER NOT NULL,
    "condition" TEXT,
    "status" "copy_status" NOT NULL DEFAULT 'available',

    CONSTRAINT "copy_pkey" PRIMARY KEY ("copy_id")
);

-- CreateTable
CREATE TABLE "fine" (
    "fine_id" SERIAL NOT NULL,
    "borrowing_id" INTEGER NOT NULL,
    "amount" DECIMAL(8,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT "fine_pkey" PRIMARY KEY ("fine_id")
);

-- CreateTable
CREATE TABLE "reader" (
    "reader_id" SERIAL NOT NULL,
    "reader_last_name" TEXT NOT NULL,
    "reader_first_name" TEXT NOT NULL,
    "phone_number" TEXT,
    "email" TEXT,
    "registration_date" DATE NOT NULL DEFAULT CURRENT_DATE,
    "status" "reader_status" NOT NULL DEFAULT 'active',

    CONSTRAINT "reader_pkey" PRIMARY KEY ("reader_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "book_isbn_key" ON "book"("isbn");

-- CreateIndex
CREATE UNIQUE INDEX "fine_borrowing_id_key" ON "fine"("borrowing_id");

-- CreateIndex
CREATE UNIQUE INDEX "reader_email_key" ON "reader"("email");

-- AddForeignKey
ALTER TABLE "book_author" ADD CONSTRAINT "book_author_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "author"("author_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_author" ADD CONSTRAINT "book_author_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "book"("book_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "borrowing" ADD CONSTRAINT "borrowing_copy_id_fkey" FOREIGN KEY ("copy_id") REFERENCES "copy"("copy_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "borrowing" ADD CONSTRAINT "borrowing_reader_id_fkey" FOREIGN KEY ("reader_id") REFERENCES "reader"("reader_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "copy" ADD CONSTRAINT "copy_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "book"("book_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "fine" ADD CONSTRAINT "fine_borrowing_id_fkey" FOREIGN KEY ("borrowing_id") REFERENCES "borrowing"("borrowing_id") ON DELETE NO ACTION ON UPDATE NO ACTION;
