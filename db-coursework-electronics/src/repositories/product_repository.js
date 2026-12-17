// Перший параметр db - це або knex, або відкрита транзакція.

function findProducts(db, { categoryId, maxPrice, search, limit, offset }) {
  const query = db('products as p')
    .join('brands as b', 'b.brand_id', 'p.brand_id')
    .join('categories as c', 'c.category_id', 'p.category_id')
    .whereNull('p.deleted_at')
    .select('p.product_id', 'b.name as brand', 'p.model', 'c.name as category', 'p.price', 'p.stock_quantity')
    .orderBy([{ column: 'p.price' }, { column: 'p.product_id' }])
    .limit(limit)
    .offset(offset);

  if (categoryId) query.where('p.category_id', categoryId);
  if (maxPrice) query.where('p.price', '<=', maxPrice);
  if (search) query.whereRaw("b.name || ' ' || p.model ILIKE ?", [`%${search}%`]);
  return query;
}

// SELECT ... FOR UPDATE. Сортування за id потрібне, щоб дві транзакції
// блокували рядки в одному порядку і не потрапляли в deadlock.
function lockActiveProducts(trx, ids) {
  return trx('products')
    .whereIn('product_id', ids)
    .whereNull('deleted_at')
    .orderBy('product_id')
    .forUpdate();
}

function changeStock(trx, productId, delta) {
  return trx('products').where('product_id', productId).increment('stock_quantity', delta);
}

function markDeleted(trx, productId) {
  return trx('products').where('product_id', productId).update({ deleted_at: trx.fn.now() });
}

function hasActiveOrders(trx, productId) {
  return trx('order_items as oi')
    .join('customer_orders as o', 'o.order_id', 'oi.order_id')
    .where('oi.product_id', productId)
    .whereIn('o.status', ['new', 'paid'])
    .first('o.order_id');
}

async function insertReview(db, { productId, accountId, rating, comment }) {
  const [review] = await db('reviews')
    .insert({ product_id: productId, account_id: accountId, rating, comment })
    .returning('*');
  return review;
}

module.exports = { findProducts, lockActiveProducts, changeStock, markDeleted, hasActiveOrders, insertReview };
