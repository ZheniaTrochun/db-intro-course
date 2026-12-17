const db = require('../db');
const products = require('../repositories/product_repository');
const { notFound, conflict } = require('../errors');
const { validateReview } = require('../validators');

const listProducts = (filters) => products.findProducts(db, filters);

// М'яке видалення: товар зникає з каталогу, але лишається в старих замовленнях.
async function deleteProduct(productId) {
  await db.transaction(async (trx) => {
    const [product] = await products.lockActiveProducts(trx, [productId]);
    if (!product) throw notFound(`Товар ${productId} не знайдено`);
    if (await products.hasActiveOrders(trx, productId)) {
      throw conflict('Товар є в невідправлених замовленнях');
    }
    await products.markDeleted(trx, productId);
  });
}

async function addReview(productId, input) {
  validateReview(input);
  return db.transaction(async (trx) => {
    const [product] = await products.lockActiveProducts(trx, [productId]);
    if (!product) throw notFound(`Товар ${productId} не знайдено`);
    const { accountId, rating, comment } = input;
    return products.insertReview(trx, { productId, accountId, rating, comment });
  });
}

module.exports = { listProducts, deleteProduct, addReview };
