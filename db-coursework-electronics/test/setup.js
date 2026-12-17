// Тести працюють в окремій базі: її створюємо, якщо ще немає, і чистимо перед кожним тестом.
const knex = require('knex');
const config = require('../knexfile');

const testDatabase = process.env.TEST_DATABASE || 'electronics_store_test';
const mainConnection = { ...config.connection };
if (mainConnection.database === testDatabase) throw new Error('Тестова база має відрізнятися від основної');
config.connection.database = testDatabase; // до require('../src/db')

const db = require('../src/db');
const app = require('../src/app');

let server;

async function start() {
  const admin = knex({ client: 'pg', connection: mainConnection });
  const { rows } = await admin.raw('SELECT 1 FROM pg_database WHERE datname = ?', [testDatabase]);
  if (rows.length === 0) await admin.raw('CREATE DATABASE ??', [testDatabase]);
  await admin.destroy();

  await db.migrate.latest();
  await new Promise((resolve) => { server = app.listen(0, resolve); });
}

async function reset() {
  await db.raw(`TRUNCATE reviews, order_items, customer_orders, products, brands, categories, accounts
                RESTART IDENTITY CASCADE`);
  await db.seed.run();
}

async function stop() {
  await new Promise((resolve) => { server.close(resolve); });
  await db.destroy();
}

async function request(method, path, body) {
  const res = await fetch(`http://localhost:${server.address().port}${path}`, {
    method,
    headers: { 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return { status: res.status, body: res.status === 204 ? null : await res.json() };
}

const stockOf = async (id) => (await db('products').where('product_id', id).first()).stock_quantity;
const countRows = async (table) => Number((await db(table).count('* as n').first()).n);

module.exports = { db, start, reset, stop, request, stockOf, countRows };
