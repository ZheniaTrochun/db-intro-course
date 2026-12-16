# Аналітичні запити

## monthlyRevenue
Який місячний дохід за категоріями? JOIN 4 таблиць, GROUP BY, лише оплачені замовлення.
```sql
    SELECT c.name AS category, to_char(o.order_date, 'YYYY-MM') AS month,
           COUNT(DISTINCT o.order_id)::int AS orders, SUM(i.quantity * i.unit_price) AS revenue
    FROM orders o
    JOIN order_item i USING (order_id)
    JOIN product p USING (product_id)
    JOIN category c USING (category_id)
    WHERE o.status IN ('paid', 'shipped', 'delivered')
    GROUP BY c.category_id, c.name, month
    ORDER BY month DESC, revenue DESC
```

## topProducts
Які 3 товари найприбутковіші в кожній категорії? CTE та віконна DENSE_RANK.
```sql
    WITH sales AS (
      SELECT p.category_id, p.product_id, p.name, SUM(i.quantity * i.unit_price) AS revenue
      FROM product p JOIN order_item i USING (product_id) JOIN orders o USING (order_id)
      WHERE o.status IN ('paid', 'shipped', 'delivered')
      GROUP BY p.product_id
    ), ranked AS (
      SELECT *, DENSE_RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC)::int AS place FROM sales
    )
    SELECT * FROM ranked WHERE place <= 3 ORDER BY category_id, place
```

## customerValue
Хто найцінніші клієнти? CTE рахує суми замовлень, далі SUM, AVG, HAVING, RANK.
```sql
    WITH totals AS (
      SELECT a.customer_id, o.order_id, SUM(i.quantity * i.unit_price) AS total
      FROM address a JOIN orders o USING (address_id) JOIN order_item i USING (order_id)
      WHERE o.status IN ('paid', 'shipped', 'delivered')
      GROUP BY a.customer_id, o.order_id
    )
    SELECT c.customer_id, c.first_name, c.last_name, COUNT(*)::int AS orders,
           SUM(t.total) AS spent, ROUND(AVG(t.total), 2) AS average_order,
           RANK() OVER (ORDER BY SUM(t.total) DESC)::int AS place
    FROM totals t JOIN customer c USING (customer_id)
    GROUP BY c.customer_id
    HAVING SUM(t.total) > 0
    ORDER BY place
```
