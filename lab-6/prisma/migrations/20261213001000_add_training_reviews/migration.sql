CREATE TABLE "training_reviews" (
    "review_id" SERIAL NOT NULL,
    "customer_id" INTEGER NOT NULL,
    "training_id" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "training_reviews_pkey" PRIMARY KEY ("review_id")
);

CREATE UNIQUE INDEX "training_reviews_customer_id_training_id_key"
    ON "training_reviews"("customer_id", "training_id");

CREATE INDEX "training_reviews_training_id_idx"
    ON "training_reviews"("training_id");

ALTER TABLE "training_reviews"
    ADD CONSTRAINT "training_reviews_customer_id_fkey"
    FOREIGN KEY ("customer_id") REFERENCES "customers"("customer_id")
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "training_reviews"
    ADD CONSTRAINT "training_reviews_training_id_fkey"
    FOREIGN KEY ("training_id") REFERENCES "trainings"("training_id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
