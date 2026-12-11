-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "customer" (
    "customerid" SERIAL NOT NULL,
    "customerfirstname" VARCHAR(100) NOT NULL,
    "customerphone" VARCHAR(30) NOT NULL,
    "customeremail" VARCHAR(150) NOT NULL,
    "customerpassword" VARCHAR(250) NOT NULL,
    "customerlastname" VARCHAR(100) NOT NULL DEFAULT '',

    CONSTRAINT "customer_pkey" PRIMARY KEY ("customerid")
);

-- CreateTable
CREATE TABLE "good" (
    "goodid" SERIAL NOT NULL,
    "goodname" VARCHAR(150) NOT NULL,
    "goodprice" BIGINT NOT NULL,
    "goodstatus" VARCHAR(50) NOT NULL DEFAULT 'In Stock',
    "gooddescription" TEXT,
    "goodquantity" INTEGER NOT NULL,

    CONSTRAINT "good_pkey" PRIMARY KEY ("goodid")
);

-- CreateTable
CREATE TABLE "order" (
    "orderid" SERIAL NOT NULL,
    "customerid" INTEGER NOT NULL,
    "orderdeliveryplace" VARCHAR(255) NOT NULL,
    "postcode" VARCHAR(20) NOT NULL DEFAULT '',

    CONSTRAINT "order_pkey" PRIMARY KEY ("orderid")
);

-- CreateTable
CREATE TABLE "orderitem" (
    "orderid" INTEGER NOT NULL,
    "goodid" INTEGER NOT NULL,
    "quantity" INTEGER NOT NULL,
    "priceatpurchase" BIGINT NOT NULL,

    CONSTRAINT "orderitem_pkey" PRIMARY KEY ("orderid","goodid")
);

-- CreateTable
CREATE TABLE "payment" (
    "paymentid" SERIAL NOT NULL,
    "orderid" INTEGER NOT NULL,
    "paymentprice" BIGINT NOT NULL,
    "paymentdate" DATE NOT NULL DEFAULT CURRENT_DATE,
    "paymentmethod" VARCHAR(50) NOT NULL,
    "paymentstatus" VARCHAR(50) NOT NULL,

    CONSTRAINT "payment_pkey" PRIMARY KEY ("paymentid")
);

-- CreateTable
CREATE TABLE "review" (
    "customerid" INTEGER NOT NULL,
    "goodid" INTEGER NOT NULL,
    "reviewtext" TEXT,
    "reviewgrade" INTEGER,

    CONSTRAINT "review_pkey" PRIMARY KEY ("customerid","goodid")
);

-- CreateIndex
CREATE UNIQUE INDEX "customer_customerphone_key" ON "customer"("customerphone");

-- CreateIndex
CREATE UNIQUE INDEX "customer_customeremail_key" ON "customer"("customeremail");

-- AddForeignKey
ALTER TABLE "order" ADD CONSTRAINT "order_customerid_fkey" FOREIGN KEY ("customerid") REFERENCES "customer"("customerid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "orderitem" ADD CONSTRAINT "orderitem_goodid_fkey" FOREIGN KEY ("goodid") REFERENCES "good"("goodid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "orderitem" ADD CONSTRAINT "orderitem_orderid_fkey" FOREIGN KEY ("orderid") REFERENCES "order"("orderid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payment" ADD CONSTRAINT "payment_orderid_fkey" FOREIGN KEY ("orderid") REFERENCES "order"("orderid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_customerid_fkey" FOREIGN KEY ("customerid") REFERENCES "customer"("customerid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "review" ADD CONSTRAINT "review_goodid_fkey" FOREIGN KEY ("goodid") REFERENCES "good"("goodid") ON DELETE NO ACTION ON UPDATE NO ACTION;

