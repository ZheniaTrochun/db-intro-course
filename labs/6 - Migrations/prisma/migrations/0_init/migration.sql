-- Baseline for the existing schema from Lab 5.
-- This migration is recorded as already applied on the existing database.
-- It is not executed against that database.

CREATE TABLE "hall" (
    "hallid" SERIAL NOT NULL,
    "hallname" VARCHAR(50) NOT NULL,
    "totalseats" INTEGER NOT NULL,
    CONSTRAINT "hall_pkey" PRIMARY KEY ("hallid"),
    CONSTRAINT "hall_totalseats_check" CHECK ("totalseats" > 0)
);

CREATE TABLE "seat" (
    "seatid" SERIAL NOT NULL,
    "hallid" INTEGER NOT NULL,
    "rownumber" INTEGER NOT NULL,
    "seatnumber" INTEGER NOT NULL,
    "seattype" VARCHAR(50) NOT NULL DEFAULT 'Standard',
    CONSTRAINT "seat_pkey" PRIMARY KEY ("seatid"),
    CONSTRAINT "seat_rownumber_check" CHECK ("rownumber" > 0),
    CONSTRAINT "seat_seatnumber_check" CHECK ("seatnumber" > 0)
);

CREATE TABLE "client" (
    "clientid" SERIAL NOT NULL,
    "fullname" VARCHAR(100) NOT NULL,
    "email" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,
    CONSTRAINT "client_pkey" PRIMARY KEY ("clientid")
);
CREATE UNIQUE INDEX "client_email_key" ON "client"("email");
CREATE UNIQUE INDEX "client_phone_key" ON "client"("phone");

CREATE TABLE "movie" (
    "movieid" SERIAL NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "releaseyear" INTEGER,
    "baseprice" DECIMAL(8, 2) NOT NULL,
    CONSTRAINT "movie_pkey" PRIMARY KEY ("movieid"),
    CONSTRAINT "movie_releaseyear_check" CHECK ("releaseyear" > 1900),
    CONSTRAINT "movie_baseprice_check" CHECK ("baseprice" >= 0)
);

CREATE TABLE "genre" (
    "genreid" SERIAL NOT NULL,
    "genrename" VARCHAR(100) NOT NULL,
    CONSTRAINT "genre_pkey" PRIMARY KEY ("genreid")
);
CREATE UNIQUE INDEX "genre_genrename_key" ON "genre"("genrename");

CREATE TABLE "movie_genre" (
    "movieid" INTEGER NOT NULL,
    "genreid" INTEGER NOT NULL,
    CONSTRAINT "movie_genre_pkey" PRIMARY KEY ("movieid", "genreid")
);

CREATE TABLE "screening" (
    "screeningid" SERIAL NOT NULL,
    "movieid" INTEGER NOT NULL,
    "hallid" INTEGER NOT NULL,
    "showtime" TIMESTAMP(6) NOT NULL,
    CONSTRAINT "screening_pkey" PRIMARY KEY ("screeningid")
);
CREATE UNIQUE INDEX "screening_hallid_showtime_key" ON "screening"("hallid", "showtime");

CREATE TABLE "ORDER" (
    "orderid" SERIAL NOT NULL,
    "clientid" INTEGER NOT NULL,
    "orderdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ORDER_pkey" PRIMARY KEY ("orderid")
);

CREATE TABLE "ticket" (
    "ticketid" SERIAL NOT NULL,
    "orderid" INTEGER NOT NULL,
    "seatid" INTEGER NOT NULL,
    "screeningid" INTEGER NOT NULL,
    CONSTRAINT "ticket_pkey" PRIMARY KEY ("ticketid")
);
CREATE UNIQUE INDEX "ticket_seatid_screeningid_key" ON "ticket"("seatid", "screeningid");

CREATE TABLE "payment" (
    "paymentid" SERIAL NOT NULL,
    "orderid" INTEGER NOT NULL,
    "amount" DECIMAL(10, 2) NOT NULL,
    "paymentdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "paymentmethod" VARCHAR(50) NOT NULL,
    CONSTRAINT "payment_pkey" PRIMARY KEY ("paymentid"),
    CONSTRAINT "payment_amount_check" CHECK ("amount" > 0)
);

ALTER TABLE "seat"
    ADD CONSTRAINT "seat_hallid_fkey"
    FOREIGN KEY ("hallid") REFERENCES "hall"("hallid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "movie_genre"
    ADD CONSTRAINT "movie_genre_movieid_fkey"
    FOREIGN KEY ("movieid") REFERENCES "movie"("movieid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "movie_genre"
    ADD CONSTRAINT "movie_genre_genreid_fkey"
    FOREIGN KEY ("genreid") REFERENCES "genre"("genreid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "screening"
    ADD CONSTRAINT "screening_movieid_fkey"
    FOREIGN KEY ("movieid") REFERENCES "movie"("movieid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "screening"
    ADD CONSTRAINT "screening_hallid_fkey"
    FOREIGN KEY ("hallid") REFERENCES "hall"("hallid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "ORDER"
    ADD CONSTRAINT "ORDER_clientid_fkey"
    FOREIGN KEY ("clientid") REFERENCES "client"("clientid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "ticket"
    ADD CONSTRAINT "ticket_orderid_fkey"
    FOREIGN KEY ("orderid") REFERENCES "ORDER"("orderid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "ticket"
    ADD CONSTRAINT "ticket_seatid_fkey"
    FOREIGN KEY ("seatid") REFERENCES "seat"("seatid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE "ticket"
    ADD CONSTRAINT "ticket_screeningid_fkey"
    FOREIGN KEY ("screeningid") REFERENCES "screening"("screeningid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE "payment"
    ADD CONSTRAINT "payment_orderid_fkey"
    FOREIGN KEY ("orderid") REFERENCES "ORDER"("orderid")
    ON DELETE NO ACTION ON UPDATE NO ACTION;
