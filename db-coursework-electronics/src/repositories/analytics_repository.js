// Аналітика написана чистим SQL: з CTE і віконними функціями так читати легше, ніж через builder.
// Виручкою вважаємо оплачені, відправлені та доставлені замовлення.

const MONTHLY_REVENUE = `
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
`;

const TOP_PRODUCTS = `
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
`;

async function monthlyRevenue(db) {
  return (await db.raw(MONTHLY_REVENUE)).rows;
}

async function topProducts(db, limit) {
  return (await db.raw(TOP_PRODUCTS, [limit])).rows;
}

module.exports = { monthlyRevenue, topProducts };
