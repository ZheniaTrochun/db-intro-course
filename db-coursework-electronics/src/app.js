const express = require('express');
const db = require('./db');
const analytics = require('./repositories/analytics_repository');
const orderService = require('./services/order_service');
const productService = require('./services/product_service');
const { AppError, badRequest, fromDatabase } = require('./errors');
const { parseId, parsePage, isStatus } = require('./validators');

const app = express();
app.use(express.json());

const optionalId = (value, name) => (value === undefined ? undefined : parseId(value, name));

app.get('/products', async (req, res) => {
  const { categoryId, maxPrice, search } = req.query;
  if (search !== undefined && typeof search !== 'string') throw badRequest('search має бути текстом');
  res.json(await productService.listProducts({
    categoryId: optionalId(categoryId, 'categoryId'),
    maxPrice: optionalId(maxPrice, 'maxPrice'),
    search,
    ...parsePage(req.query),
  }));
});

app.delete('/products/:id', async (req, res) => {
  await productService.deleteProduct(parseId(req.params.id));
  res.status(204).end();
});

app.post('/products/:id/reviews', async (req, res) => {
  res.status(201).json(await productService.addReview(parseId(req.params.id), req.body));
});

app.get('/orders', async (req, res) => {
  const { accountId, status } = req.query;
  if (status !== undefined && !isStatus(status)) throw badRequest('Невідомий статус');
  res.json(await orderService.listOrders({
    accountId: optionalId(accountId, 'accountId'), status, ...parsePage(req.query),
  }));
});

app.get('/orders/:id', async (req, res) => {
  res.json(await orderService.getOrder(parseId(req.params.id)));
});

app.post('/orders', async (req, res) => {
  res.status(201).json(await orderService.createOrder(req.body));
});

app.patch('/orders/:id/status', async (req, res) => {
  res.json(await orderService.changeStatus(parseId(req.params.id), req.body?.status));
});

app.delete('/orders/:id', async (req, res) => {
  await orderService.deleteOrder(parseId(req.params.id));
  res.status(204).end();
});

app.get('/analytics/monthly-revenue', async (req, res) => {
  res.json(await analytics.monthlyRevenue(db));
});

app.get('/analytics/top-products', async (req, res) => {
  res.json(await analytics.topProducts(db, parseId(req.query.limit ?? '3', 'limit')));
});

app.use((req, res) => res.status(404).json({ error: 'Такого маршруту немає' }));

app.use((err, req, res, next) => {
  const known = err instanceof AppError ? err : fromDatabase(err);
  if (known) return res.status(known.status).json({ error: known.message });
  if (err.type === 'entity.parse.failed') return res.status(400).json({ error: 'Некоректний JSON' });
  console.error(err);
  return res.status(500).json({ error: 'Внутрішня помилка сервера' });
});

module.exports = app;
