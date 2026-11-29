-- Query 4: What share of customers buy more than once?
-- A "customer" is a customer_unique_id (a real person). customer_id is per order,
-- so using it would make the repeat rate look like zero.
-- Only DELIVERED orders are counted, to match the other queries.
-- Revenue is summed to one row per order BEFORE joining, so nothing is double-counted.

WITH order_revenue AS (
    SELECT order_id, SUM(price) AS revenue
    FROM olist.order_items
    GROUP BY order_id
),
customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id)    AS n_orders,
        COALESCE(SUM(r.revenue), 0)   AS revenue
    FROM olist.orders o
    JOIN olist.customers c      ON c.customer_id = o.customer_id
    LEFT JOIN order_revenue r   ON r.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN n_orders = 1 THEN '1 order'
        WHEN n_orders = 2 THEN '2 orders'
        ELSE '3+ orders'
    END                                                          AS order_group,
    COUNT(*)                                                     AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)           AS pct_customers,
    ROUND(SUM(revenue), 2)                                       AS revenue,
    ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1)   AS pct_revenue
FROM customer_orders
GROUP BY 1
ORDER BY 1;
