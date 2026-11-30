CREATE TABLE "visitors" (
    "visitor_id" SERIAL NOT NULL,
    "visitor_name" VARCHAR(100) NOT NULL,
    "student_id" INTEGER NOT NULL,
    "check_in" TIMESTAMPTZ(0) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "check_out" TIMESTAMPTZ(0),

    CONSTRAINT "visitors_pkey" PRIMARY KEY ("visitor_id"),
    CONSTRAINT "visitors_student_id_fkey"
        FOREIGN KEY ("student_id") REFERENCES "students"("student_id")
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "visitors_student_id_check_in_idx"
    ON "visitors"("student_id", "check_in");
