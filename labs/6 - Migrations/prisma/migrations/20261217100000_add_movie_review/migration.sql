CREATE TABLE "movie_review" (
    "reviewid" SERIAL NOT NULL,
    "clientid" INTEGER NOT NULL,
    "movieid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" VARCHAR(500),
    "reviewdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "movie_review_pkey" PRIMARY KEY ("reviewid"),
    CONSTRAINT "movie_review_rating_check" CHECK ("rating" >= 1 AND "rating" <= 5)
);

CREATE UNIQUE INDEX "movie_review_clientid_movieid_key"
    ON "movie_review"("clientid", "movieid");

ALTER TABLE "movie_review"
    ADD CONSTRAINT "movie_review_clientid_fkey"
    FOREIGN KEY ("clientid") REFERENCES "client"("clientid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "movie_review"
    ADD CONSTRAINT "movie_review_movieid_fkey"
    FOREIGN KEY ("movieid") REFERENCES "movie"("movieid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;
