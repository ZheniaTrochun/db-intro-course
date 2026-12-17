const { badRequest } = require('./errors');

const MAX_INT = 2147483647; // межа типу INTEGER у PostgreSQL
const PAYMENT_METHODS = ['card_online', 'cash_on_delivery'];

// Дозволені переходи між статусами замовлення.
const TRANSITIONS = {
  new: ['paid', 'cancelled'],
  paid: ['shipped', 'cancelled'],
  shipped: ['delivered'],
  delivered: [],
  cancelled: [],
};

const isPositiveInt = (value) => Number.isInteger(value) && value > 0 && value <= MAX_INT;

// Число з URL: "12" -> 12, усе інше - помилка 400.
function parseId(value, name = 'id') {
  const number = /^\d+$/.test(value) ? Number(value) : NaN;
  if (!isPositiveInt(number)) throw badRequest(`${name} має бути додатним цілим числом`);
  return number;
}

function parsePage({ page = '1', limit = '10' }) {
  const size = parseId(limit, 'limit');
  if (size > 100) throw badRequest('limit не може бути більше 100');
  return { limit: size, offset: (parseId(page, 'page') - 1) * size };
}

function validateOrder({ accountId, paymentMethod, deliveryAddress, items } = {}) {
  if (!isPositiveInt(accountId)) throw badRequest('accountId має бути додатним цілим числом');
  if (!PAYMENT_METHODS.includes(paymentMethod)) {
    throw badRequest(`paymentMethod має бути одним із: ${PAYMENT_METHODS.join(', ')}`);
  }
  if (typeof deliveryAddress !== 'string' || !deliveryAddress.trim()) {
    throw badRequest('deliveryAddress не може бути порожнім');
  }
  if (!Array.isArray(items) || items.length === 0) throw badRequest('Замовлення має містити товари');
  for (const item of items) {
    if (!isPositiveInt(item?.productId) || !isPositiveInt(item?.quantity)) {
      throw badRequest('productId і quantity мають бути додатними цілими числами');
    }
  }
  if (new Set(items.map((item) => item.productId)).size !== items.length) {
    throw badRequest('Товар у замовленні не може повторюватись');
  }
}

function validateReview({ accountId, rating, comment } = {}) {
  if (!isPositiveInt(accountId)) throw badRequest('accountId має бути додатним цілим числом');
  if (!Number.isInteger(rating) || rating < 1 || rating > 5) throw badRequest('rating має бути від 1 до 5');
  if (comment != null && typeof comment !== 'string') throw badRequest('comment має бути текстом');
}

const canChangeStatus = (from, to) => TRANSITIONS[from].includes(to);
const isStatus = (value) => Object.hasOwn(TRANSITIONS, value);

module.exports = { parseId, parsePage, validateOrder, validateReview, canChangeStatus, isStatus };
