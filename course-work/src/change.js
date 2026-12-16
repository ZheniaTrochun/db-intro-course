const { prisma, Prisma, check, int, money } = require('./db');
const NEXT = { new: ['cancelled'], paid: ['shipped', 'cancelled'], shipped: ['delivered'] };

// песимістичне блокування замовлення
async function lockOrder(tx, id) {
  await tx.$queryRaw`SELECT order_id FROM orders WHERE order_id = ${id} FOR UPDATE`;
  const order = await tx.orders.findUnique({ where: { order_id: id }, include: { order_item: true, payment: true } });
  check(order, 'Замовлення не знайдено', 404);
  return order;
}
const sum = (rows, f) => rows.reduce((s, r) => s.plus(f(r)), new Prisma.Decimal(0));

const changeOrderStatus = (orderId, status) => prisma.$transaction(async (tx) => {
  const id = int(orderId, 'order_id');
  const order = await lockOrder(tx, id);
  check(NEXT[order.status]?.includes(status), `Перехід ${order.status} → ${status} заборонено`, 409);
  if (status === 'cancelled') {
    for (const i of [...order.order_item].sort((a, b) => a.product_id - b.product_id)) {
      await tx.product.update({ where: { product_id: i.product_id }, data: { stock_qty: { increment: i.quantity }, version: { increment: 1 } } });
    }
  }
  return tx.orders.update({ where: { order_id: id }, data: { status } });
});

const addPayment = (orderId, { amount, method }) => prisma.$transaction(async (tx) => {
  const id = int(orderId, 'order_id');
  const value = new Prisma.Decimal(money(amount)).toDecimalPlaces(2);
  check(['card', 'bank_transfer', 'cash'].includes(method), 'Невідомий спосіб оплати');
  const order = await lockOrder(tx, id);
  check(order.status === 'new', 'Замовлення не очікує оплати', 409);
  const total = sum(order.order_item, (i) => i.unit_price.times(i.quantity));
  const paid = sum(order.payment.filter((p) => p.status === 'successful'), (p) => p.amount).plus(value);
  check(paid.lte(total), 'Сума перевищує борг', 409);
  await tx.payment.create({ data: { order_id: id, amount: value, method, status: 'successful', paid_at: new Date() } });
  if (paid.eq(total)) await tx.orders.update({ where: { order_id: id }, data: { status: 'paid' } });
  return tx.orders.findUnique({ where: { order_id: id }, include: { payment: true } });
});

// оптимістичне блокування за version
async function updatePrice(productId, { price, version }) {
  const product_id = int(productId, 'product_id');
  const { count } = await prisma.product.updateMany({
    where: { product_id, version: int(version, 'version'), is_active: true },
    data: { price: money(price), version: { increment: 1 } },
  });
  check(count === 1, 'Товар змінено іншим користувачем або він недоступний', 409);
  return prisma.product.findUnique({ where: { product_id } });
}

const deleteOrder = (orderId) => prisma.$transaction(async (tx) => {
  const order_id = int(orderId, 'order_id');
  const order = await lockOrder(tx, order_id);
  check(order.status === 'cancelled', 'Видаляти можна лише скасовані замовлення', 409);
  check(!order.payment.some((p) => p.status === 'successful'), 'Є успішні платежі, історію треба зберегти', 409);
  await tx.payment.deleteMany({ where: { order_id } });
  await tx.order_item.deleteMany({ where: { order_id } });
  return tx.orders.delete({ where: { order_id } });
});

// soft delete
const deactivateProduct = (id) => prisma.product.update({
  where: { product_id: int(id, 'product_id') }, data: { is_active: false, version: { increment: 1 } } });

// hard delete: category_details видаляється каскадно; категорію з товарами захищає FK
const deleteCategory = (id) => prisma.category.delete({ where: { category_id: int(id, 'category_id') } });

module.exports = { changeOrderStatus, addPayment, updatePrice, deleteOrder, deactivateProduct, deleteCategory };
