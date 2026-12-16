ALTER TABLE "product" ADD COLUMN "version" INTEGER NOT NULL DEFAULT 1;
CREATE INDEX "orders_status_order_date_idx" ON "orders"("status", "order_date");
CREATE INDEX "product_category_id_price_idx" ON "product"("category_id", "price");
CREATE INDEX "order_item_product_id_idx" ON "order_item"("product_id");
CREATE INDEX "address_customer_id_idx" ON "address"("customer_id");
