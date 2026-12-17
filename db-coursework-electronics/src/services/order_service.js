const db = require('../db');
const orders = require('../repositories/order_repository');
const products = require('../repositories/product_repository');
const { badRequest, notFound, conflict } = require('../errors');
const { validateOrder, canChangeStatus, isStatus } = require('../validators');

// Створення: замовлення + позиції + списання зі складу в одній транзакції.
// Будь-яка помилка всередині db.transaction робить ROLLBACK.
async function createOrder(input) {
  validateOrder(input);
  const { items } = input;

  return db.transaction(async (trx) => {
    const locked = await products.lockActiveProducts(trx, items.map((item) => item.productId));
    const byId = new Map(locked.map((product) => [product.product_id, product]));

    const orderId = await orders.insertOrder(trx, input);

    const rows = items.map(({ productId, quantity }) => {
      const product = byId.get(productId);
      if (!product) throw notFound(`Товар ${productId} не знайдено`);
      if (product.stock_quantity < quantity) {
        throw conflict(`Недостатньо товару ${productId}: є ${product.stock_quantity}, треба ${quantity}`);
      }
      return { order_id: orderId, product_id: productId, quantity, unit_price: product.price };
    });
    await orders.insertItems(trx, rows);

    for (const { productId, quantity } of items) {
      await products.changeStock(trx, productId, -quantity);
    }
    return orders.findOrderWithItems(trx, orderId);
  });
}

// Оновлення: рядок замовлення блокується (песимістичне блокування), тому другий
// одночасний запит дочекається першого і побачить уже новий статус.
async function changeStatus(orderId, status) {
  if (!isStatus(status)) throw badRequest('Невідомий статус');

  return db.transaction(async (trx) => {
    const order = await orders.lockOrder(trx, orderId);
    if (!order) throw notFound(`Замовлення ${orderId} не знайдено`);
    if (!canChangeStatus(order.status, status)) {
      throw conflict(`Не можна змінити статус ${order.status} на ${status}`);
    }

    await orders.updateStatus(trx, orderId, status);
    if (status === 'cancelled') {
      for (const item of await orders.findItems(trx, orderId)) {
        await products.changeStock(trx, item.product_id, item.quantity);
      }
    }
    return orders.findOrderWithItems(trx, orderId);
  });
}

// Жорстке видалення: тільки скасовані замовлення (товар на склад уже повернуто).
async function deleteOrder(orderId) {
  await db.transaction(async (trx) => {
    const order = await orders.lockOrder(trx, orderId);
    if (!order) throw notFound(`Замовлення ${orderId} не знайдено`);
    if (order.status !== 'cancelled') throw conflict('Видалити можна тільки скасоване замовлення');
    await orders.deleteOrder(trx, orderId);
  });
}

async function getOrder(orderId) {
  const order = await orders.findOrderWithItems(db, orderId);
  if (!order) throw notFound(`Замовлення ${orderId} не знайдено`);
  return order;
}

const listOrders = (filters) => orders.findOrders(db, filters);

module.exports = { createOrder, changeStatus, deleteOrder, getOrder, listOrders };
