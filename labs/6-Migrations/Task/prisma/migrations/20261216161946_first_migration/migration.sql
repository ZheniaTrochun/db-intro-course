-- CreateEnum
CREATE TYPE "category" AS ENUM ('Science', 'Politics', 'Technology');

-- CreateEnum
CREATE TYPE "categoryenum" AS ENUM ('Science', 'Politics', 'Technology');

-- CreateEnum
CREATE TYPE "languageenum" AS ENUM ('Ukrainian', 'English', 'Chinese');

-- CreateTable
CREATE TABLE "article_category" (
    "article_id" INTEGER NOT NULL,
    "category" INTEGER NOT NULL,

    CONSTRAINT "article_category_pkey" PRIMARY KEY ("article_id","category")
);

-- CreateTable
CREATE TABLE "article_source" (
    "article_id" INTEGER NOT NULL,
    "source" INTEGER NOT NULL,

    CONSTRAINT "article_source_pkey" PRIMARY KEY ("article_id","source")
);

-- CreateTable
CREATE TABLE "articles" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "language" VARCHAR(100),

    CONSTRAINT "articles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categories" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "languages" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "languages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "revisions" (
    "article_id" INTEGER NOT NULL,
    "relative_id" INTEGER NOT NULL,
    "user" VARCHAR(100),
    "date" DATE,
    "content" TEXT,

    CONSTRAINT "revisions_pkey" PRIMARY KEY ("article_id","relative_id")
);

-- CreateTable
CREATE TABLE "sources" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "url" VARCHAR(1000) NOT NULL,

    CONSTRAINT "sources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "users" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "categories_name_key" ON "categories"("name");

-- CreateIndex
CREATE UNIQUE INDEX "languages_name_key" ON "languages"("name");

-- CreateIndex
CREATE UNIQUE INDEX "sources_url_key" ON "sources"("url");

-- CreateIndex
CREATE UNIQUE INDEX "users_name_key" ON "users"("name");

-- AddForeignKey
ALTER TABLE "article_category" ADD CONSTRAINT "article_category_category_fkey" FOREIGN KEY ("category") REFERENCES "categories"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "article_source" ADD CONSTRAINT "article_source_article_id_fkey" FOREIGN KEY ("article_id") REFERENCES "articles"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "article_source" ADD CONSTRAINT "article_source_source_fkey" FOREIGN KEY ("source") REFERENCES "sources"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "articles" ADD CONSTRAINT "articles_language_fkey" FOREIGN KEY ("language") REFERENCES "languages"("name") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "revisions" ADD CONSTRAINT "revisions_article_id_fkey" FOREIGN KEY ("article_id") REFERENCES "articles"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "revisions" ADD CONSTRAINT "revisions_user_fkey" FOREIGN KEY ("user") REFERENCES "users"("name") ON DELETE NO ACTION ON UPDATE NO ACTION;
