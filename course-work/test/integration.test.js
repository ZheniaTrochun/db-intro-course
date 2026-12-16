const test = require('node:test'), assert = require('node:assert/strict');
const { prisma } = require('../src/db');
const c = require('../src/create'), u = require('../src/change'), r = require('../src/read'), a = require('../src/analytics');
let cat, product, customer, address_id;
const order = (quantity = 2) => c.createOrder({ address_id, items: [{ product_id: product.product_id, quantity }] });
const stock = async () => (await prisma.product.findUnique({ where: { product_id: product.product_id } })).stock_qty;

test.beforeEach(async () => {
  await prisma.$executeRaw`TRUNCATE customer, address, category, category_details, product, orders, order_item, payment, review RESTART IDENTITY CASCADE`;
  cat = await c.createCategory({ name: 'Тест', description: 'Опис', products: [{ name: 'Миша', price: 100, stock_qty: 5 }] });
  product = cat.product[0];
  customer = await c.registerCustomer({ first_name: 'А', last_name: 'Б', email: 'a@b.ua', address: { city: 'Київ', street: 'В', building: '1', postal_code: '01001' } });
  address_id = customer.address[0].address_id;
});
test.after(() => prisma.$disconnect());

test('замовлення зменшує склад, помилка відкочується', async () => {
  await order();
  assert.equal(await stock(), 3);
  await assert.rejects(order(10), /замало/);
  assert.equal(await prisma.orders.count(), 1);
});
test('паралельні замовлення не перепродають товар', async () => {
  const res = await Promise.allSettled([order(4), order(4)]);
  assert.equal(res.filter((x) => x.status === 'fulfilled').length, 1);
  assert.equal(await stock(), 1);
});
test('унікальний email', async () => {
  await assert.rejects(c.registerCustomer({ ...customer, address: customer.address[0] }), { code: 'P2002' });
});
test('оплата, читання та аналітика', async () => {
  const { order_id } = await order();
  await assert.rejects(u.addPayment(order_id, { amount: 500, method: 'card' }), /перевищує/);
  assert.equal((await u.addPayment(order_id, { amount: 200, method: 'card' })).status, 'paid');
  assert.equal(Number((await a.monthlyRevenue())[0].revenue), 200);
  assert.equal((await a.topProducts())[0].place, 1);
  assert.equal(Number((await a.customerValue())[0].spent), 200);
  assert.equal((await r.products({})).length, 1);
  assert.equal((await r.search({ text: 'миш' })).length, 1);
  assert.equal((await r.orders({ status: 'paid' })).length, 1);
  assert.equal((await r.customerOrders({ customer_id: customer.customer_id })).length, 1);
  assert.equal((await r.reviews({ product_id: product.product_id })).length, 0);
  assert.equal((await r.categories({}))[0].details.description, 'Опис');
  await assert.rejects(u.deleteOrder(order_id), /скасовані/);
});
test('скасування повертає склад і дозволяє видалення', async () => {
  const { order_id } = await order();
  await u.changeOrderStatus(order_id, 'cancelled');
  assert.equal(await stock(), 5);
  await u.deleteOrder(order_id);
  assert.equal(await prisma.order_item.count(), 0);
});
test('optimistic lock, soft delete, FK і cascade', async () => {
  const args = [product.product_id, { price: 120, version: product.version }];
  await u.updatePrice(...args);
  await assert.rejects(u.updatePrice(...args), /змінено/);
  await u.deactivateProduct(product.product_id);
  assert.equal((await r.products({})).length, 0);
  await assert.rejects(u.deleteCategory(cat.category_id), { code: 'P2003' });
  await prisma.product.deleteMany();
  await u.deleteCategory(cat.category_id);
  assert.equal(await prisma.category_details.count(), 0);
});
