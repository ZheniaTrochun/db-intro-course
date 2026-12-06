-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "book_language" AS ENUM ('uk', 'en', 'zh');

-- CreateEnum
CREATE TYPE "book_status" AS ENUM ('draft', 'published', 'archived');

-- CreateEnum
CREATE TYPE "notification_setting" AS ENUM ('all', 'recomend', 'nothing');

-- CreateEnum
CREATE TYPE "rate_status" AS ENUM ('draft', 'pending', 'approved', 'rejected');

-- CreateEnum
CREATE TYPE "rate_type" AS ENUM ('comment', 'review');

-- CreateEnum
CREATE TYPE "subscription_level" AS ENUM ('guest', 'basic', 'premium');

-- CreateEnum
CREATE TYPE "subscription_plan" AS ENUM ('basic', 'premium');

-- CreateEnum
CREATE TYPE "user_role" AS ENUM ('user', 'mod', 'admin');

-- CreateTable
CREATE TABLE "book" (
    "isbn" VARCHAR(20) NOT NULL,
    "title" VARCHAR(255) NOT NULL,
    "status" "book_status" NOT NULL DEFAULT 'draft',
    "subscription_level" "subscription_level" NOT NULL DEFAULT 'guest',

    CONSTRAINT "book_pkey" PRIMARY KEY ("isbn")
);

-- CreateTable
CREATE TABLE "book_author" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "book_isbn" VARCHAR(20) NOT NULL,

    CONSTRAINT "book_author_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "book_genre" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "book_isbn" VARCHAR(20) NOT NULL,
    "genre_id" UUID NOT NULL,

    CONSTRAINT "book_genre_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "book_metadata" (
    "book_isbn" VARCHAR(20) NOT NULL,
    "description" TEXT,
    "publication_date" TIMESTAMP(6),
    "pages" INTEGER,
    "language" "book_language" NOT NULL DEFAULT 'uk',

    CONSTRAINT "book_metadata_pkey" PRIMARY KEY ("book_isbn")
);

-- CreateTable
CREATE TABLE "book_on_shelf" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "book_isbn" VARCHAR(20) NOT NULL,
    "shelf_id" UUID NOT NULL,

    CONSTRAINT "book_on_shelf_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "genre" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "parent_genre_id" UUID,
    "title" VARCHAR(150) NOT NULL,
    "description" TEXT,

    CONSTRAINT "genre_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "on_genre_subscription" (
    "subscription_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subscriber_id" UUID NOT NULL,
    "genre_id" UUID NOT NULL,
    "subscription_date" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "notification_settings" "notification_setting" NOT NULL DEFAULT 'all',

    CONSTRAINT "on_genre_subscription_pkey" PRIMARY KEY ("subscription_id")
);

-- CreateTable
CREATE TABLE "on_user_subscription" (
    "subscription_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subscriber_id" UUID NOT NULL,
    "subscribed_on_id" UUID NOT NULL,
    "subscription_date" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "notification_settings" "notification_setting" NOT NULL DEFAULT 'all',

    CONSTRAINT "on_user_subscription_pkey" PRIMARY KEY ("subscription_id")
);

-- CreateTable
CREATE TABLE "rate" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "book_isbn" VARCHAR(20) NOT NULL,
    "text" TEXT,
    "rating" INTEGER,
    "type" "rate_type" NOT NULL,
    "status" "rate_status" NOT NULL DEFAULT 'pending',

    CONSTRAINT "rate_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "shelf" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID,
    "title" VARCHAR(150) NOT NULL,
    "description" TEXT,

    CONSTRAINT "shelf_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_profile" (
    "user_id" UUID NOT NULL,
    "avatar_image_url" TEXT,
    "profile_description" TEXT,
    "name" VARCHAR(50),
    "surname" VARCHAR(50),
    "phone" VARCHAR(20),

    CONSTRAINT "user_profile_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "user_subscription" (
    "user_id" UUID NOT NULL,
    "subscription_date" TIMESTAMP(6),
    "next_pay" TIMESTAMP(6),
    "plan" "subscription_plan" NOT NULL,

    CONSTRAINT "user_subscription_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "nickname" VARCHAR(50) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "pass_hash" VARCHAR(255) NOT NULL,
    "role" "user_role" NOT NULL DEFAULT 'user',

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "book_title_key" ON "book"("title");

-- CreateIndex
CREATE UNIQUE INDEX "uq_book_author" ON "book_author"("user_id", "book_isbn");

-- CreateIndex
CREATE UNIQUE INDEX "uq_book_genre" ON "book_genre"("book_isbn", "genre_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq_book_on_shelf" ON "book_on_shelf"("book_isbn", "shelf_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq_genre_subscription" ON "on_genre_subscription"("subscriber_id", "genre_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq_user_subscription" ON "on_user_subscription"("subscriber_id", "subscribed_on_id");

-- CreateIndex
CREATE UNIQUE INDEX "user_profile_phone_key" ON "user_profile"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "users_nickname_key" ON "users"("nickname");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- AddForeignKey
ALTER TABLE "book_author" ADD CONSTRAINT "book_author_book_isbn_fkey" FOREIGN KEY ("book_isbn") REFERENCES "book"("isbn") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_author" ADD CONSTRAINT "book_author_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_genre" ADD CONSTRAINT "book_genre_book_isbn_fkey" FOREIGN KEY ("book_isbn") REFERENCES "book"("isbn") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_genre" ADD CONSTRAINT "book_genre_genre_id_fkey" FOREIGN KEY ("genre_id") REFERENCES "genre"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_metadata" ADD CONSTRAINT "book_metadata_book_isbn_fkey" FOREIGN KEY ("book_isbn") REFERENCES "book"("isbn") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_on_shelf" ADD CONSTRAINT "book_on_shelf_book_isbn_fkey" FOREIGN KEY ("book_isbn") REFERENCES "book"("isbn") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "book_on_shelf" ADD CONSTRAINT "book_on_shelf_shelf_id_fkey" FOREIGN KEY ("shelf_id") REFERENCES "shelf"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "genre" ADD CONSTRAINT "genre_parent_genre_id_fkey" FOREIGN KEY ("parent_genre_id") REFERENCES "genre"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "on_genre_subscription" ADD CONSTRAINT "on_genre_subscription_genre_id_fkey" FOREIGN KEY ("genre_id") REFERENCES "genre"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "on_genre_subscription" ADD CONSTRAINT "on_genre_subscription_subscriber_id_fkey" FOREIGN KEY ("subscriber_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "on_user_subscription" ADD CONSTRAINT "on_user_subscription_subscribed_on_id_fkey" FOREIGN KEY ("subscribed_on_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "on_user_subscription" ADD CONSTRAINT "on_user_subscription_subscriber_id_fkey" FOREIGN KEY ("subscriber_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rate" ADD CONSTRAINT "rate_book_isbn_fkey" FOREIGN KEY ("book_isbn") REFERENCES "book"("isbn") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rate" ADD CONSTRAINT "rate_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "shelf" ADD CONSTRAINT "shelf_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "user_profile" ADD CONSTRAINT "user_profile_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "user_subscription" ADD CONSTRAINT "user_subscription_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
