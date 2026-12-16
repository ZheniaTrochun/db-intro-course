const http = require('node:http');
const { AppError } = require('./db');
const c = require('./create'), u = require('./change'), r = require('./read'), a = require('./analytics');

const routes = [
  ['POST', /^\/orders$/, (_, b) => c.createOrder(b)],
  ['POST', /^\/customers$/, (_, b) => c.registerCustomer(b)],
  ['POST', /^\/categories$/, (_, b) => c.createCategory(b)],
  ['PATCH', /^\/orders\/(\d+)\/status$/, (id, b) => u.changeOrderStatus(id, b.status)],
  ['POST', /^\/orders\/(\d+)\/payments$/, (id, b) => u.addPayment(id, b)],
  ['PATCH', /^\/products\/(\d+)\/price$/, (id, b) => u.updatePrice(id, b)],
  ['DELETE', /^\/orders\/(\d+)$/, (id) => u.deleteOrder(id)],
  ['DELETE', /^\/products\/(\d+)$/, (id) => u.deactivateProduct(id)],
  ['DELETE', /^\/categories\/(\d+)$/, (id) => u.deleteCategory(id)],
  ...Object.entries(r).map(([n, f]) => ['GET', new RegExp(`^/${n}$`), (_, __, q) => f(q)]),
  ...Object.entries(a).map(([n, f]) => ['GET', new RegExp(`^/analytics/${n}$`), () => f()]),
];
const CODES = { P2002: [409, 'Такий запис уже існує'], P2003: [409, 'Порушення зовнішнього ключа'], P2025: [404, 'Запис не знайдено'] };

http.createServer(async (req, res) => {
  const send = (status, data) => { res.writeHead(status, { 'content-type': 'application/json; charset=utf-8' }); res.end(JSON.stringify(data)); };
  try {
    const url = new URL(req.url, 'http://localhost');
    const route = routes.find(([m, re]) => m === req.method && re.test(url.pathname));
    if (!route) return send(404, { error: 'Маршрут не знайдено' });
    let raw = '';
    for await (const chunk of req) { raw += chunk; if (raw.length > 1e6) throw new AppError(413, 'Завеликий запит'); }
    let body;
    try { body = JSON.parse(raw || '{}') ?? {}; } catch { throw new AppError(400, 'Некоректний JSON'); }
    send(200, await route[2](url.pathname.match(route[1])[1], body, Object.fromEntries(url.searchParams)));
  } catch (e) {
    const [status, error] = e instanceof AppError ? [e.status, e.message] : CODES[e.code] ?? [500, 'Внутрішня помилка'];
    if (status === 500) console.error(e);
    send(status, { error });
  }
}).listen(3000);
