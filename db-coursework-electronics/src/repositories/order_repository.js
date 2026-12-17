function findOrders(db, { accountId, status, limit, offset }) {
  const query = db('customer_orders as o')
    .join('accounts as a', 'a.account_id', 'o.account_id')
    .select('o.order_id', 'a.full_name', 'o.created_at', 'o.status', 'o.payment_method')
    .orderBy([{ column: 'o.created_at', order: 'desc' }, { column: 'o.order_id', order: 'desc' }])
    .limit(limit)
    .offset(offset);

  if (accountId) query.where('o.account_id', accountId);
  if (status) query.where('o.status', status);
  return query;
}

async function findOrderWithItems(db, orderId) {
  const order = await db('customer_orders').where('order_id', orderId).first();
  if (!order) return null;

  order.items = await db('order_items as oi')
    .join('products as p', 'p.product_id', 'oi.product_id')
    .join('brands as b', 'b.brand_id', 'p.brand_id')
    .where('oi.order_id', orderId)
    .select('oi.product_id', 'b.name as brand', 'p.model', 'oi.quantity', 'oi.unit_price')
    .orderBy('oi.product_id');

  // Суму не зберігаємо в таблиці, бо вона обчислюється з позицій.
  const { total } = await db('order_items')
    .where('order_id', orderId)
    .first(db.raw('SUM(quantity * unit_price) AS total'));
  order.total = total;
  return order;
}

async function insertOrder(trx, { accountId, paymentMethod, deliveryAddress }) {
  const [order] = await trx('customer_orders')
    .insert({ account_id: accountId, payment_method: paymentMethod, delivery_address: deliveryAddress })
    .returning('order_id');
  return order.order_id;
}

function insertItems(trx, items) {
  return trx('order_items').insert(items);
}

function lockOrder(trx, orderId) {
  return trx('customer_orders').where('order_id', orderId).forUpdate().first();
}

function findItems(trx, orderId) {
  return trx('order_items').where('order_id', orderId).orderBy('product_id');
}

function updateStatus(trx, orderId, status) {
  return trx('customer_orders').where('order_id', orderId).update({ status });
}

// Позиції видаляє сама база: order_items має ON DELETE CASCADE.
function deleteOrder(trx, orderId) {
  return trx('customer_orders').where('order_id', orderId).del();
}

module.exports = {
  findOrders, findOrderWithItems, insertOrder, insertItems, lockOrder, findItems, updateStatus, deleteOrder,
};
