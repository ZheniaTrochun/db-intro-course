# Backend інтернет-магазину

Клієнти, каталог, замовлення, оплата та аналітика. Виконала: Брижниченко Злата ІМ-51

Стек: Node.js 22, PostgreSQL 17, Prisma 6.19, node:test.

## Запуск
1. Скопіюйте `env.example` у `.env`
2. `docker compose up -d --build`
3. Демо-дані (один раз): `docker compose exec app npx prisma db execute --file prisma/seed-lab5.sql --schema prisma/schema.prisma`.

## Тести
Усі: `docker compose exec app npm test` (окрема база `shop_test`). Один файл: `docker compose exec app node --test test/unit.test.js`.

## Структура
`src/create.js`, `change.js`, `read.js`, `analytics.js`, `server.js` (HTTP); `prisma/` (схема, міграції); `test/`; `docs/`.

## API
- POST `/orders`, `/customers`, `/categories`, `/orders/:id/payments`
- PATCH `/orders/:id/status`, `/products/:id/price`
- DELETE `/orders/:id`, `/products/:id`, `/categories/:id`
- GET `/products`, `/search?text=`, `/orders?status=`, `/customerOrders?customer_id=`, `/reviews?product_id=`, `/categories`
- GET `/analytics/monthlyRevenue`, `/analytics/topProducts`, `/analytics/customerValue`

Приклад: `curl -X POST localhost:3000/orders -H "content-type: application/json" -d '{"address_id":1,"items":[{"product_id":1,"quantity":1}]}'`
