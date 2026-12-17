const { test } = require('node:test');
const assert = require('node:assert/strict');
const { parseId, parsePage, validateOrder, validateReview, canChangeStatus, isStatus } = require('../../src/validators');
const { fromDatabase } = require('../../src/errors');

const order = (changes) => ({
  accountId: 1, paymentMethod: 'card_online', deliveryAddress: 'Київ', items: [{ productId: 1, quantity: 1 }], ...changes,
});

test('parseId приймає тільки додатні цілі числа', () => {
  assert.equal(parseId('12'), 12);
  for (const bad of ['0', '-1', '1.5', 'abc', '', '99999999999', undefined]) {
    assert.throws(() => parseId(bad), { status: 400 });
  }
});

test('parsePage рахує offset і обмежує limit', () => {
  assert.deepEqual(parsePage({}), { limit: 10, offset: 0 });
  assert.deepEqual(parsePage({ page: '3', limit: '5' }), { limit: 5, offset: 10 });
  assert.throws(() => parsePage({ limit: '101' }), { status: 400 });
});

test('validateOrder пропускає правильне замовлення', () => {
  assert.doesNotThrow(() => validateOrder(order()));
});

test('validateOrder відхиляє неправильні дані', () => {
  const badOrders = [
    undefined,
    order({ accountId: '1' }),
    order({ paymentMethod: 'bitcoin' }),
    order({ deliveryAddress: '   ' }),
    order({ items: [] }),
    order({ items: [null] }),
    order({ items: [{ productId: 1, quantity: 0 }] }),
    order({ items: [{ productId: 1, quantity: 1 }, { productId: 1, quantity: 2 }] }),
  ];
  for (const bad of badOrders) assert.throws(() => validateOrder(bad), { status: 400 });
});

test('validateReview перевіряє оцінку', () => {
  assert.doesNotThrow(() => validateReview({ accountId: 1, rating: 5 }));
  for (const rating of [0, 6, 4.5, '5']) {
    assert.throws(() => validateReview({ accountId: 1, rating }), { status: 400 });
  }
});

test('статуси змінюються тільки за дозволеними переходами', () => {
  assert.equal(canChangeStatus('new', 'paid'), true);
  assert.equal(canChangeStatus('paid', 'cancelled'), true);
  assert.equal(canChangeStatus('new', 'delivered'), false);
  assert.equal(canChangeStatus('shipped', 'cancelled'), false);
  assert.equal(isStatus('toString'), false);
});

test('коди помилок PostgreSQL перетворюються на HTTP-статуси', () => {
  assert.equal(fromDatabase({ code: '23503' }).status, 400);
  assert.equal(fromDatabase({ code: '23505' }).status, 409);
  assert.equal(fromDatabase({ code: '23514' }).status, 400);
  assert.equal(fromDatabase(new Error('інше')), null);
});
