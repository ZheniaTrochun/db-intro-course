const { test, before, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const { start, reset, stop, request, countRows, db } = require('../setup');

before(start);
beforeEach(reset);
after(stop);

const models = (res) => res.body.map((p) => p.model);

test('каталог: фільтри, пошук, сортування за ціною, пагінація', async () => {
  assert.deepEqual(models(await request('GET', '/products?categoryId=1&maxPrice=35000')),
    ['Galaxy A56', 'Pixel 9', 'Galaxy S25']);
  assert.deepEqual(models(await request('GET', '/products?search=apple')), ['iPad Air', 'iPhone 16', 'MacBook Air 13']);
  assert.deepEqual(models(await request('GET', '/products?limit=2&page=2')), ['Pixel 9', 'Galaxy S25']);
  assert.equal((await request('GET', '/products?categoryId=abc')).status, 400);
});

test('каталог: SQL-ін\'єкція в пошуку лишається звичайним текстом', async () => {
  const res = await request('GET', `/products?search=${encodeURIComponent("'; DROP TABLE reviews; --")}`);
  assert.equal(res.status, 200);
  assert.deepEqual(res.body, []);
  assert.equal(await countRows('reviews'), 4);
});

test('м\'яке видалення: товару немає в каталозі, але він є в старому замовленні', async () => {
  assert.equal((await request('DELETE', '/products/1')).status, 204);

  assert.ok(!models(await request('GET', '/products')).includes('Galaxy S25'));
  assert.equal((await request('GET', '/orders/1')).body.items[0].model, 'Galaxy S25');
  assert.ok((await db('products').where('product_id', 1).first()).deleted_at);

  const order = { accountId: 1, paymentMethod: 'card_online', deliveryAddress: 'Київ', items: [{ productId: 1, quantity: 1 }] };
  assert.equal((await request('POST', '/orders', order)).status, 404);
  assert.equal((await request('DELETE', '/products/1')).status, 404);
});

test('м\'яке видалення: не можна, поки товар є в невідправленому замовленні', async () => {
  assert.equal((await request('DELETE', '/products/3')).status, 409); // замовлення 11 має статус new
  assert.equal((await db('products').where('product_id', 3).first()).deleted_at, null);
});

test('відгук: створення, повтор (UNIQUE), неіснуючий покупець або товар', async () => {
  const review = { accountId: 4, rating: 5, comment: 'Топ' };
  const created = await request('POST', '/products/2/reviews', review);
  assert.equal(created.status, 201);
  assert.equal(created.body.rating, 5);

  assert.equal((await request('POST', '/products/2/reviews', review)).status, 409);
  assert.equal((await request('POST', '/products/2/reviews', { ...review, accountId: 999 })).status, 400);
  assert.equal((await request('POST', '/products/999/reviews', review)).status, 404);
  assert.equal(await countRows('reviews'), 5);
});

test('обмеження CHECK у базі не дають записати неправильні дані напряму', async () => {
  await assert.rejects(db('products').where('product_id', 1).update({ stock_quantity: -1 }), { code: '23514' });
  await assert.rejects(db('customer_orders').where('order_id', 1).update({ status: 'lost' }), { code: '23514' });
});
