-- CreateTable
CREATE TABLE "target_sighting" (
    "sighting_id" SERIAL NOT NULL,
    "target_id" INTEGER NOT NULL,
    "latitude" DECIMAL(9,6) NOT NULL,
    "longitude" DECIMAL(9,6) NOT NULL,
    "speed_kmh" INTEGER,
    "seen_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "target_sighting_pkey" PRIMARY KEY ("sighting_id")
);

-- CreateIndex
CREATE INDEX "target_sighting_target_id_idx" ON "target_sighting"("target_id");

-- AddForeignKey
ALTER TABLE "target_sighting" ADD CONSTRAINT "target_sighting_target_id_fkey" FOREIGN KEY ("target_id") REFERENCES "air_target"("target_id") ON DELETE CASCADE ON UPDATE CASCADE;
