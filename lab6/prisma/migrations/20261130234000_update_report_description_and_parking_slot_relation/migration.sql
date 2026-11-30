ALTER TABLE "reports"
    ALTER COLUMN "description" TYPE VARCHAR(10000);

CREATE UNIQUE INDEX "parking_slots_user_id_dorm_id_key"
    ON "parking_slots"("user_id", "dorm_id");
