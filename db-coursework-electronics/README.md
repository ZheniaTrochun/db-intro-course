# Курсова робота: інтернет-магазин електроніки

Виконав: Єремов Дмитро Миколайович, ІМ-51 (індивідуально)

Backend магазину електроніки: каталог товарів, замовлення зі списанням зі складу, відгуки та звіти про продажі. Предметна область та сама, що в лабораторних 1-6. Схему взято з лабораторної 5 (3НФ) і спрощено: без кошиків та характеристик товарів.

## Технології

- Node.js 22, JavaScript, Express 5
- PostgreSQL 16
- Knex 3 (SQL builder і міграції)
- тести: вбудований у Node.js `node:test`
- Docker Compose

## Запуск

```bash
git clone -b coursework-electronics https://github.com/removvi/db-intro-course.git
cd db-intro-course/db-coursework-electronics
docker compose up -d --build
```

Контейнер застосунку сам виконує міграції, додає демо-дані (якщо база порожня) і запускає сервер на http://localhost:3000. PostgreSQL доступний на порту 5433.

Логін, пароль і порти мають значення за замовчуванням. Щоб їх змінити, треба скопіювати `.env.example` у `.env` і відредагувати.

Зупинити: `docker compose down`. Зупинити і видалити дані: `docker compose down -v`.

### Без Docker для застосунку

Потрібен Node.js 22. У Docker запускається тільки база:

```bash
docker compose up -d db
npm ci
npm run migrate
npm run seed
npm start
```

## Тести

```bash
docker compose run --rm app npm test                                         # усі
docker compose run --rm app node --test test/integration/orders.test.js      # один файл
docker compose run --rm app npm run test:coverage                            # з покриттям
```

Тести створюють окрему базу `electronics_store_test` і чистять її перед кожним інтеграційним тестом. Основна база не змінюється.

## Структура

```
migrations/         таблиці та індекси
seeds/              демо-дані
src/app.js          маршрути HTTP та обробка помилок
src/validators.js   перевірка вхідних даних, правила зміни статусу
src/services/       бізнес-логіка і транзакції
src/repositories/   запити до бази
test/unit/          тести без бази
test/integration/   тести через HTTP з реальною базою
docs/schema.md      ER-діаграма, таблиці, індекси
docs/queries.md     аналітичні запити
```

## Що де реалізовано

| Вимога | Маршрут | Код |
|---|---|---|
| Створення | `POST /orders` | `createOrder` в `order_service.js` |
| Оновлення | `PATCH /orders/:id/status` | `changeStatus` в `order_service.js` |
| М'яке видалення | `DELETE /products/:id` | `deleteProduct` в `product_service.js` |
| Жорстке видалення | `DELETE /orders/:id` | `deleteOrder` в `order_service.js` |
| Простий запит 1 | `GET /products` | `findProducts` в `product_repository.js` |
| Простий запит 2 | `GET /orders` | `findOrders` в `order_repository.js` |
| Аналітика 1 | `GET /analytics/monthly-revenue` | `analytics_repository.js` |
| Аналітика 2 | `GET /analytics/top-products` | `analytics_repository.js` |

Ще є `GET /orders/:id` (замовлення з позиціями) і `POST /products/:id/reviews` (відгук, один від покупця на товар).

## Приклади

Каталог: смартфони до 35000 грн, перша сторінка.

```bash
curl "http://localhost:3000/products?categoryId=1&maxPrice=35000&page=1&limit=10"
```

Пошук за назвою: `GET /products?search=galaxy`. Замовлення покупця: `GET /orders?accountId=1&status=delivered`.

Створити замовлення:

```bash
curl -X POST http://localhost:3000/orders -H "Content-Type: application/json" \
  -d '{"accountId": 2, "paymentMethod": "card_online", "deliveryAddress": "Lviv, Horodotska 20", "items": [{"productId": 4, "quantity": 2}]}'
```

```json
{
  "order_id": 12,
  "account_id": 2,
  "created_at": "2026-12-17T02:12:04.288Z",
  "status": "new",
  "payment_method": "card_online",
  "delivery_address": "Lviv, Horodotska 20",
  "items": [
    { "product_id": 4, "brand": "Samsung", "model": "Galaxy A56", "quantity": 2, "unit_price": "18999.00" }
  ],
  "total": "37998.00"
}
```

Змінити статус і видалити:

```bash
curl -X PATCH http://localhost:3000/orders/12/status -H "Content-Type: application/json" -d '{"status": "cancelled"}'
curl -X DELETE http://localhost:3000/orders/12
```

Дозволені переходи: `new` -> `paid` -> `shipped` -> `delivered`. Скасувати можна з `new` або `paid`, тоді товар повертається на склад.

Помилки приходять як `{"error": "текст"}`: 400 - неправильні дані, 404 - запису немає, 409 - конфлікт (не вистачає товару, заборонений перехід, повторний відгук).
