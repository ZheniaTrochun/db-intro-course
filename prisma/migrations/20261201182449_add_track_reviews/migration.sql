-- CreateTable
CREATE TABLE "track_reviews" (
    "review_id" BIGSERIAL NOT NULL,
    "track_id" BIGINT NOT NULL,
    "user_id" BIGINT NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" VARCHAR(500),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "track_reviews_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "track_reviews_track_id_user_id_key" ON "track_reviews"("track_id", "user_id");

-- AddForeignKey
ALTER TABLE "track_reviews" ADD CONSTRAINT "track_reviews_track_id_fkey" FOREIGN KEY ("track_id") REFERENCES "tracks"("track_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "track_reviews" ADD CONSTRAINT "track_reviews_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("user_id") ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE "track_reviews" ADD CONSTRAINT "track_reviews_rating_check" CHECK (rating BETWEEN 1 AND 5);