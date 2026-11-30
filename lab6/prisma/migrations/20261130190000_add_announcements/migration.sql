BEGIN;

CREATE TABLE "announcements" (
    "announcement_id" SERIAL NOT NULL,
    "dorm_id" INTEGER NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "body" VARCHAR(10000) NOT NULL,
    "created_at" TIMESTAMPTZ(0) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "announcements_pkey" PRIMARY KEY ("announcement_id"),
    CONSTRAINT "announcements_dorm_id_fkey"
        FOREIGN KEY ("dorm_id") REFERENCES "dorms"("dorm_id")
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "announcements_dorm_id_idx" ON "announcements"("dorm_id");

COMMIT;
