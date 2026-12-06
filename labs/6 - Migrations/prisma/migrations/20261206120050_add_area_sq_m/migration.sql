
ALTER TABLE "property" ADD COLUMN     "area_sq_m" DOUBLE PRECISION NOT NULL;

ALTER TABLE "property" ADD CONSTRAINT "chk_property_area_positive" CHECK ("area_sq_m" > 0);