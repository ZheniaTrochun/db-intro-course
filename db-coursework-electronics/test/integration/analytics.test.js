const { test, before, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const { start, reset, stop, request } = require('../setup');

before(start);
beforeEach(reset);
after(stop);

test('виручка за місяцями: суми, частка місяця, наростаючий підсумок', async () => {
  const { body } = await request('GET', '/analytics/monthly-revenue');
  const row = (month, category) => body.find((r) => r.month === month && r.category === category);

  // жовтень, смартфони: 35999 + 2 * 18999
  assert.deepEqual(row('2026-10', 'Смартфони'), {
    month: '2026-10', category: 'Смартфони', orders_count: 2, units_sold: 3,
    revenue: '73997.00', month_share_percent: '47.13', category_running_total: '73997.00',
  });
  // скасований MacBook (замовлення 4) не враховано
  assert.equal(row('2026-10', 'Ноутбуки').revenue, '52999.00');
  // нове неоплачене замовлення 11 не враховано
  assert.equal(row('2026-12', 'Смартфони').revenue, '41999.00');
  // 73997 + 168995 + 41999
  assert.equal(row('2026-12', 'Смартфони').category_running_total, '284991.00');
});

test('топ товарів: місця в категорії та середня оцінка', async () => {
  const { body } = await request('GET', '/analytics/top-products?limit=2');
  const phones = body.filter((r) => r.category === 'Смартфони');

  assert.deepEqual(phones, [
    { category: 'Смартфони', place: 1, product: 'Apple iPhone 16', units_sold: 3, revenue: '125997.00', avg_rating: null },
    { category: 'Смартфони', place: 2, product: 'Samsung Galaxy S25', units_sold: 2, revenue: '68998.00', avg_rating: '4.50' },
  ]);
  assert.equal((await request('GET', '/analytics/top-products?limit=0')).status, 400);
});
