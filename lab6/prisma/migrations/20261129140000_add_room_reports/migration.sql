CREATE TYPE "report_status" AS ENUM ('submitted', 'in_progress', 'resolved');

CREATE TABLE "reports" (
    "report_id" SERIAL NOT NULL,
    "student_id" INTEGER NOT NULL,
    "room_id" INTEGER NOT NULL,
    "issue_type" VARCHAR(100) NOT NULL,
    "description" TEXT NOT NULL,
    "created_at" DATE NOT NULL DEFAULT CURRENT_DATE,
    "status" "report_status" NOT NULL DEFAULT 'submitted',

    CONSTRAINT "reports_pkey" PRIMARY KEY ("report_id")
);

CREATE INDEX "reports_student_id_idx" ON "reports"("student_id");
CREATE INDEX "reports_room_id_idx" ON "reports"("room_id");
CREATE INDEX "reports_status_idx" ON "reports"("status");

ALTER TABLE "reports"
    ADD CONSTRAINT "reports_student_id_fkey"
    FOREIGN KEY ("student_id") REFERENCES "students"("student_id")
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "reports"
    ADD CONSTRAINT "reports_room_id_fkey"
    FOREIGN KEY ("room_id") REFERENCES "rooms"("room_id")
    ON DELETE RESTRICT ON UPDATE CASCADE;
