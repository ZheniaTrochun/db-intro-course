-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "ORDER" (
    "orderid" SERIAL NOT NULL,
    "clientid" INTEGER NOT NULL,
    "orderdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ORDER_pkey" PRIMARY KEY ("orderid")
);

-- CreateTable
CREATE TABLE "client" (
    "clientid" SERIAL NOT NULL,
    "last_name" VARCHAR(50) NOT NULL,
    "first_name" VARCHAR(50) NOT NULL,
    "middle_name" VARCHAR(50),
    "email" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(20) NOT NULL,
    "registered_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "client_pkey" PRIMARY KEY ("clientid")
);

-- CreateTable
CREATE TABLE "hall" (
    "hallid" SERIAL NOT NULL,
    "hall_type_id" INTEGER NOT NULL,
    "hallnumber" VARCHAR(50) NOT NULL,
    "totalseats" INTEGER NOT NULL,

    CONSTRAINT "hall_pkey" PRIMARY KEY ("hallid")
);

-- CreateTable
CREATE TABLE "hall_type" (
    "hall_type_id" SERIAL NOT NULL,
    "type_name" VARCHAR(50) NOT NULL,
    "description" TEXT,

    CONSTRAINT "hall_type_pkey" PRIMARY KEY ("hall_type_id")
);

-- CreateTable
CREATE TABLE "movie" (
    "movieid" SERIAL NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "genre" VARCHAR(100) NOT NULL,
    "releaseyear" INTEGER,
    "baseprice" DECIMAL(8,2) NOT NULL,

    CONSTRAINT "movie_pkey" PRIMARY KEY ("movieid")
);

-- CreateTable
CREATE TABLE "payment" (
    "paymentid" SERIAL NOT NULL,
    "orderid" INTEGER NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "paymentdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "paymentmethod" VARCHAR(50) NOT NULL,

    CONSTRAINT "payment_pkey" PRIMARY KEY ("paymentid")
);

-- CreateTable
CREATE TABLE "seat" (
    "seatid" SERIAL NOT NULL,
    "hallid" INTEGER NOT NULL,
    "rownumber" INTEGER NOT NULL,
    "seatnumber" INTEGER NOT NULL,
    "seattype" VARCHAR(50) NOT NULL DEFAULT 'Standard',

    CONSTRAINT "seat_pkey" PRIMARY KEY ("seatid")
);

-- CreateTable
CREATE TABLE "ticket" (
    "ticketid" SERIAL NOT NULL,
    "orderid" INTEGER NOT NULL,
    "movieid" INTEGER NOT NULL,
    "seatid" INTEGER NOT NULL,
    "showtime" TIMESTAMP(6) NOT NULL,

    CONSTRAINT "ticket_pkey" PRIMARY KEY ("ticketid")
);

-- CreateIndex
CREATE UNIQUE INDEX "client_email_key" ON "client"("email");

-- CreateIndex
CREATE UNIQUE INDEX "hall_hallnumber_key" ON "hall"("hallnumber");

-- CreateIndex
CREATE UNIQUE INDEX "hall_type_type_name_key" ON "hall_type"("type_name");

-- CreateIndex
CREATE UNIQUE INDEX "uq_seat_hall_row_num" ON "seat"("hallid", "rownumber", "seatnumber");

-- CreateIndex
CREATE UNIQUE INDEX "uq_ticket_seat_showtime" ON "ticket"("seatid", "showtime");

-- AddForeignKey
ALTER TABLE "ORDER" ADD CONSTRAINT "ORDER_clientid_fkey" FOREIGN KEY ("clientid") REFERENCES "client"("clientid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "hall" ADD CONSTRAINT "hall_hall_type_id_fkey" FOREIGN KEY ("hall_type_id") REFERENCES "hall_type"("hall_type_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payment" ADD CONSTRAINT "payment_orderid_fkey" FOREIGN KEY ("orderid") REFERENCES "ORDER"("orderid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "seat" ADD CONSTRAINT "seat_hallid_fkey" FOREIGN KEY ("hallid") REFERENCES "hall"("hallid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_movieid_fkey" FOREIGN KEY ("movieid") REFERENCES "movie"("movieid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_orderid_fkey" FOREIGN KEY ("orderid") REFERENCES "ORDER"("orderid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_seatid_fkey" FOREIGN KEY ("seatid") REFERENCES "seat"("seatid") ON DELETE NO ACTION ON UPDATE NO ACTION;
