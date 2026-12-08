CREATE TABLE "restaurantreview" (
    "reviewid" SERIAL NOT NULL,
    "customerid" INTEGER NOT NULL,
    "restaurantid" INTEGER NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "reviewdate" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "restaurantreview_pkey" PRIMARY KEY ("reviewid")
);

ALTER TABLE "restaurantreview"
ADD CONSTRAINT "restaurantreview_customerid_fkey"
FOREIGN KEY ("customerid") REFERENCES "customer"("customerid")
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE "restaurantreview"
ADD CONSTRAINT "restaurantreview_restaurantid_fkey"
FOREIGN KEY ("restaurantid") REFERENCES "restaurant"("restaurantid")
ON DELETE CASCADE ON UPDATE NO ACTION;