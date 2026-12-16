-- CreateTable
CREATE TABLE "trailers" (
    "trailer_id" SERIAL NOT NULL,
    "movie_id" INTEGER NOT NULL,
    "url" VARCHAR(300) NOT NULL,
    "duration_sec" INTEGER NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "trailers_pkey" PRIMARY KEY ("trailer_id")
);

-- AddForeignKey
ALTER TABLE "trailers" ADD CONSTRAINT "trailers_movie_id_fkey" FOREIGN KEY ("movie_id") REFERENCES "movies"("movie_id") ON DELETE CASCADE ON UPDATE CASCADE;
