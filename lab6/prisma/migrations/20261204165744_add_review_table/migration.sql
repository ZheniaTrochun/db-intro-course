-- CreateTable
CREATE TABLE "review" (
    "review_id" SERIAL NOT NULL,
    "session_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "review_session_id_key" ON "review"("session_id");

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "gaming_session"("session_id") ON DELETE CASCADE ON UPDATE CASCADE;
