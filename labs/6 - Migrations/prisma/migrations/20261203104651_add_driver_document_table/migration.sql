-- CreateTable
CREATE TABLE "driver_document" (
    "document_id" SERIAL NOT NULL,
    "driver_id" INTEGER NOT NULL,
    "document_type" VARCHAR(50) NOT NULL,
    "document_number" VARCHAR(50) NOT NULL,
    "expires_at" DATE,

    CONSTRAINT "driver_document_pkey" PRIMARY KEY ("document_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "driver_document_driver_id_document_type_key" ON "driver_document"("driver_id", "document_type");

-- AddForeignKey
ALTER TABLE "driver_document" ADD CONSTRAINT "driver_document_driver_id_fkey" FOREIGN KEY ("driver_id") REFERENCES "driver"("driver_id") ON DELETE CASCADE ON UPDATE CASCADE;
