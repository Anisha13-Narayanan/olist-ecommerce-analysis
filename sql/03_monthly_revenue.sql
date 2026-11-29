-- Query 1: Monthly revenue and month-over-month (MoM) growth
-- Revenue definition: sum of item price on DELIVERED orders (excludes freight).
-- Month = month the order was placed (order_purchase_timestamp).
-- order_items is already one row per item, so no payments/reviews join is needed here.

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
        COUNT(DISTINCT o.order_id)                            AS orders,
        SUM(oi.price)                                         AS revenue
    FROM olist.orders o
    JOIN olist.order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT
    order_month,
    orders,
    ROUND(revenue, 2)                                                   AS revenue,
    ROUND(LAG(revenue) OVER (ORDER BY order_month), 2)                  AS prev_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
          / NULLIF(LAG(revenue) OVER (ORDER BY order_month), 0), 1)     AS mom_growth_pct
FROM monthly
ORDER BY order_month;
