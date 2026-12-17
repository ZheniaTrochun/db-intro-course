# Аналітичні запити

Код обох запитів: `src/repositories/analytics_repository.js`. Виручкою вважаються замовлення зі статусами `paid`, `shipped`, `delivered`. Приклади виводу отримані на демо-даних з `seeds/demo.js`.

## Запит 1: виручка за місяцями та категоріями

Бізнес-питання: скільки заробила кожна категорія за місяць, яку частку місячної виручки вона дала і скільки назбирала з початку продажів?

Маршрут: `GET /analytics/monthly-revenue`

```sql
WITH monthly AS (
  SELECT to_char(o.created_at AT TIME ZONE 'Europe/Kyiv', 'YYYY-MM') AS month,
         c.name                          AS category,
         COUNT(DISTINCT o.order_id)::int AS orders_count,
         SUM(oi.quantity)::int           AS units_sold,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM customer_orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  JOIN products p     ON p.product_id = oi.product_id
  JOIN categories c   ON c.category_id = p.category_id
  WHERE o.status IN ('paid', 'shipped', 'delivered')
  GROUP BY 1, 2
)
SELECT month, category, orders_count, units_sold, revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (PARTITION BY month), 2) AS month_share_percent,
       SUM(revenue) OVER (PARTITION BY category ORDER BY month)         AS category_running_total
FROM monthly
ORDER BY month, revenue DESC, category
```

Пояснення:

- CTE `monthly` з'єднує 4 таблиці й групує продажі за місяцем і категорією. Місяць береться за київським часом.
- `COUNT(DISTINCT o.order_id)` потрібен, бо замовлення з двома товарами однієї категорії дає два рядки.
- `SUM(revenue) OVER (PARTITION BY month)` - виручка всіх категорій за місяць. На неї ділиться виручка категорії, і виходить частка у відсотках.
- `SUM(revenue) OVER (PARTITION BY category ORDER BY month)` - наростаючий підсумок категорії.

Приклад виводу:

| month | category | orders_count | units_sold | revenue | month_share_percent | category_running_total |
|---|---|---|---|---|---|---|
| 2026-10 | Смартфони | 2 | 3 | 73997.00 | 47.13 | 73997.00 |
| 2026-10 | Ноутбуки | 1 | 1 | 52999.00 | 33.76 | 52999.00 |
| 2026-10 | Планшети | 1 | 1 | 29999.00 | 19.11 | 29999.00 |
| 2026-11 | Смартфони | 3 | 5 | 168995.00 | 54.34 | 242992.00 |
| 2026-11 | Ноутбуки | 2 | 2 | 104998.00 | 33.76 | 157997.00 |
| 2026-11 | Планшети | 1 | 1 | 36999.00 | 11.90 | 66998.00 |
| 2026-12 | Планшети | 1 | 2 | 59998.00 | 38.22 | 126996.00 |
| 2026-12 | Ноутбуки | 1 | 1 | 54999.00 | 35.03 | 212996.00 |
| 2026-12 | Смартфони | 1 | 1 | 41999.00 | 26.75 | 284991.00 |

## Запит 2: топ товарів у кожній категорії

Бізнес-питання: які товари приносять найбільше грошей у своїй категорії і як їх оцінюють покупці?

Маршрут: `GET /analytics/top-products?limit=3`. Параметр `limit` (кількість місць) підставляється замість `?`.

```sql
WITH sales AS (
  SELECT p.product_id, p.category_id, b.name || ' ' || p.model AS product,
         SUM(oi.quantity)::int            AS units_sold,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM products p
  JOIN brands b          ON b.brand_id = p.brand_id
  JOIN order_items oi    ON oi.product_id = p.product_id
  JOIN customer_orders o ON o.order_id = oi.order_id
  WHERE o.status IN ('paid', 'shipped', 'delivered')
  GROUP BY p.product_id, b.name
),
ratings AS (
  SELECT product_id, ROUND(AVG(rating), 2) AS avg_rating
  FROM reviews
  GROUP BY product_id
),
ranked AS (
  SELECT s.*, RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC)::int AS place
  FROM sales s
)
SELECT c.name AS category, r.place, r.product, r.units_sold, r.revenue, rt.avg_rating
FROM ranked r
JOIN categories c    ON c.category_id = r.category_id
LEFT JOIN ratings rt ON rt.product_id = r.product_id
WHERE r.place <= ?
ORDER BY c.name, r.place, r.product
```

Пояснення:

- CTE `sales` рахує продані одиниці та виручку кожного товару.
- CTE `ratings` рахує середню оцінку окремо. Якби відгуки були приєднані прямо в `sales`, рядки продажів помножились би на кількість відгуків і виручка вийшла б завищеною.
- CTE `ranked` через `RANK()` ставить товари на місця всередині категорії. Товари з однаковою виручкою ділять місце.
- `LEFT JOIN ratings` лишає у звіті товари без відгуків, у них `avg_rating` дорівнює NULL.
- Фільтр за місцем стоїть у зовнішньому запиті, бо віконну функцію не можна писати у WHERE того самого рівня.

Приклад виводу:

| category | place | product | units_sold | revenue | avg_rating |
|---|---|---|---|---|---|
| Ноутбуки | 1 | Apple MacBook Air 13 | 2 | 109998.00 | NULL |
| Ноутбуки | 2 | Lenovo ThinkPad E16 | 2 | 102998.00 | 5.00 |
| Планшети | 1 | Apple iPad Air | 3 | 89997.00 | NULL |
| Планшети | 2 | Samsung Galaxy Tab S10 | 1 | 36999.00 | NULL |
| Смартфони | 1 | Apple iPhone 16 | 3 | 125997.00 | NULL |
| Смартфони | 2 | Samsung Galaxy S25 | 2 | 68998.00 | 4.50 |
| Смартфони | 3 | Samsung Galaxy A56 | 3 | 56997.00 | 3.00 |
