CREATE TABLE "reservation" (
    "reservation_id" SERIAL NOT NULL,
    "member_id" INTEGER NOT NULL,
    "book_id" INTEGER NOT NULL,
    "reserved_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_on" DATE NOT NULL,
    "status" VARCHAR(10) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT "reservation_pkey" PRIMARY KEY ("reservation_id")
);

CREATE INDEX "reservation_member_id_idx" ON "reservation"("member_id");

CREATE INDEX "reservation_book_id_idx" ON "reservation"("book_id");

ALTER TABLE "reservation" ADD CONSTRAINT "reservation_member_id_fkey" FOREIGN KEY ("member_id") REFERENCES "member"("member_id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "reservation" ADD CONSTRAINT "reservation_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "book"("book_id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "reservation" ADD CONSTRAINT "chk_reservation_status"
    CHECK ("status" IN ('ACTIVE', 'FULFILLED', 'CANCELLED', 'EXPIRED'));
ALTER TABLE "reservation" ADD CONSTRAINT "chk_reservation_expires"
    CHECK ("expires_on" >= "reserved_at"::date);
