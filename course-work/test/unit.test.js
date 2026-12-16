const test = require('node:test'), assert = require('node:assert/strict');
const { normalizeItems } = require('../src/create');
test('сортує позиції та відхиляє некоректні', () => {
  assert.equal(normalizeItems([{ product_id: 2, quantity: 1 }, { product_id: 1, quantity: 1 }])[0].product_id, 1);
  assert.throws(() => normalizeItems([]));
  assert.throws(() => normalizeItems([{ product_id: 1, quantity: 0 }]));
});
