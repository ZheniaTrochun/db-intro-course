// PK та UNIQUE вже мають свої індекси, тут тільки ті, яких бракує для запитів застосунку.
exports.up = (knex) => knex.raw(`
  -- каталог: фільтр за категорією, сортування за ціною, тільки невидалені товари
  CREATE INDEX idx_products_category_price
    ON products (category_id, price) WHERE deleted_at IS NULL;

  -- історія замовлень покупця, нові зверху
  CREATE INDEX idx_customer_orders_account_created
    ON customer_orders (account_id, created_at DESC);

  -- пошук замовлень за товаром (PK починається з order_id і тут не підходить)
  CREATE INDEX idx_order_items_product
    ON order_items (product_id);
`);

exports.down = (knex) => knex.raw(`
  DROP INDEX idx_products_category_price, idx_customer_orders_account_created, idx_order_items_product;
`);
