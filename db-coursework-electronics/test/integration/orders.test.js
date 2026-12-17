const { test, before, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const { start, reset, stop, request, stockOf, countRows, db } = require('../setup');

before(start);
beforeEach(reset);
after(stop);

const order = (items, changes) => ({
  accountId: 1, paymentMethod: 'card_online', deliveryAddress: 'м. Київ, вул. Хрещатик, 10', items, ...changes,
});

test('створення: замовлення з позиціями, сумою і списанням зі складу', async () => {
  const { status, body } = await request('POST', '/orders',
    order([{ productId: 1, quantity: 2 }, { productId: 4, quantity: 1 }]));

  assert.equal(status, 201);
  assert.equal(body.status, 'new');
  assert.equal(body.items.length, 2);
  assert.equal(body.total, '88997.00'); // 2 * 34999 + 18999
  assert.equal(await stockOf(1), 6);
  assert.equal(await stockOf(4), 11);
});

test('створення: ROLLBACK, якщо одного з товарів не вистачає', async () => {
  const ordersBefore = await countRows('customer_orders');
  const { status, body } = await request('POST', '/orders',
    order([{ productId: 1, quantity: 1 }, { productId: 8, quantity: 100 }]));

  assert.equal(status, 409);
  assert.match(body.error, /Недостатньо товару 8/);
  assert.equal(await countRows('customer_orders'), ordersBefore);
  assert.equal(await stockOf(1), 8);
});

test('створення: неіснуючий покупець (зовнішній ключ), товар і порожнє тіло', async () => {
  const ordersBefore = await countRows('customer_orders');
  const items = [{ productId: 1, quantity: 1 }];
  assert.equal((await request('POST', '/orders', order(items, { accountId: 999 }))).status, 400);
  assert.equal((await request('POST', '/orders', order([{ productId: 999, quantity: 1 }]))).status, 404);
  assert.equal((await request('POST', '/orders')).status, 400);
  assert.equal(await countRows('customer_orders'), ordersBefore);
  assert.equal(await stockOf(1), 8);
});

test('створення: два одночасні замовлення не продають більше, ніж є', async () => {
  // товару 5 на складі 3 шт., обидва запити хочуть по 2
  const body = order([{ productId: 5, quantity: 2 }]);
  const results = await Promise.all([request('POST', '/orders', body), request('POST', '/orders', body)]);

  assert.deepEqual(results.map((r) => r.status).sort(), [201, 409]);
  assert.equal(await stockOf(5), 1);
});

test('оновлення: статус змінюється за правилами', async () => {
  // замовлення 10 у демо-даних має статус paid
  const ok = await request('PATCH', '/orders/10/status', { status: 'shipped' });
  assert.equal(ok.status, 200);
  assert.equal(ok.body.status, 'shipped');

  assert.equal((await request('PATCH', '/orders/10/status', { status: 'new' })).status, 409);
  assert.equal((await request('PATCH', '/orders/10/status', { status: 'lost' })).status, 400);
  assert.equal((await request('PATCH', '/orders/999/status', { status: 'paid' })).status, 404);
});

test('оновлення: два одночасні скасування повертають товар на склад один раз', async () => {
  const results = await Promise.all([1, 2].map(() =>
    request('PATCH', '/orders/10/status', { status: 'cancelled' })));

  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  assert.equal(await stockOf(6), 5); // було 4, у замовленні 1
  assert.equal(await stockOf(7), 8); // було 6, у замовленні 2
});

test('жорстке видалення: скасоване замовлення зникає разом з позиціями', async () => {
  assert.equal((await request('DELETE', '/orders/4')).status, 204);
  assert.equal((await request('GET', '/orders/4')).status, 404);
  assert.equal(await db('order_items').where('order_id', 4).first(), undefined);
});

test('жорстке видалення: активне або неіснуюче замовлення видалити не можна', async () => {
  assert.equal((await request('DELETE', '/orders/1')).status, 409);
  assert.equal((await request('DELETE', '/orders/999')).status, 404);
  assert.equal((await request('GET', '/orders/1')).status, 200);
});

test('список замовлень: фільтри, сортування, пагінація', async () => {
  const all = await request('GET', '/orders?accountId=1');
  assert.deepEqual(all.body.map((o) => o.order_id), [9, 5, 1]);

  const delivered = await request('GET', '/orders?accountId=1&status=delivered');
  assert.deepEqual(delivered.body.map((o) => o.order_id), [5, 1]);

  const secondPage = await request('GET', '/orders?accountId=1&limit=2&page=2');
  assert.deepEqual(secondPage.body.map((o) => o.order_id), [1]);

  assert.equal((await request('GET', '/orders?status=lost')).status, 400);
});
